# feat: Ralph Loop Real-Time Progress Visibility

## Overview

Enhance the autonomous Ralph loop workflow with real-time stage visibility, enabling users to understand exactly what's happening during each iteration. Currently, Ralph provides only high-level progress indicators (story N of M, time estimates) while Claude execution and quality checks run as opaque operations lasting 5-15 minutes. This creates a poor feedback loop where users can't identify bottlenecks, understand current state, or know when intervention is needed.

This feature adds hierarchical stage indicators showing:
- Current operation (loading context, implementing, running checks, committing)
- Elapsed time split between active work and wait time (retries, prompts)
- Individual quality check execution status (typecheck → lint → test)
- Clear visual progression through the iteration workflow

## Problem Statement

### Current Pain Points

**1. Opaque Long-Running Operations**
- Claude execution (ralph-loop.sh:577) takes 5-15 minutes with zero visibility into progress
- Users see "Running iteration..." and must wait for completion to know what happened
- Can't distinguish between "working normally" vs "hung/stuck"

**2. Buried Quality Check Failures**
- Quality checks run sequentially but show no individual status
- Failures only surface after full iteration completes
- Users must scroll through Claude output to find which check failed

**3. Poor Time Attribution**
- Current timers show total elapsed time including API retries and user prompts
- Can't distinguish actual work time from wait time
- Makes performance analysis difficult ("Why did this story take 45 minutes?")

**4. No Intervention Points**
- Users don't know when it's safe to interrupt (between stories vs during critical operations)
- Ctrl+C leaves no indication of what was interrupted
- Can't identify bottlenecks across multiple iterations

### Impact

- **Developers**: Uncertainty during autonomous builds leads to premature cancellations or excessive waiting
- **Debugging**: Can't pinpoint performance bottlenecks without stage-level timing
- **User Experience**: Feels unresponsive compared to modern CLI tools (npm, cargo, etc.)

### Evidence from Research

From repository analysis (ralph-loop.sh):
- Line 577: Claude execution is single `claude --dangerously-skip-permissions` call with no progress
- Lines 400-423: Quality check detection happens post-execution via pattern matching
- Lines 244-272: Only high-level progress bar exists: `[████░░] 40% (8/20)`
- Lines 768-802: Duration tracking shows total time, no stage breakdown

## Proposed Solution

### Architecture: Hierarchical Stage Display

Implement a **10-stage** workflow visibility system with hierarchical updates:

**Main Stages (5):**
1. **Prerequisites & Initialization** - Git checks, dependency validation
2. **Story Selection & Context Loading** - Parse prd.json, read progress.txt
3. **Implementation** - Claude execution with elapsed work/wait timers
4. **Quality Validation** - Individual check execution (typecheck, lint, test)
5. **Progress Update** - Commit changes, update prd.json

**Sub-Stages (5):**
- **API Retry Status** - Show retry attempts and backoff countdowns
- **User Prompt Wait** - Distinguish waiting for user input
- **Individual Quality Checks** - Per-check status (running, passed, failed)
- **Git Operations** - Commit and branch operations
- **Result Analysis** - Parse Claude output for completion signals

### Display Format: Hierarchical with Updates

```
════════════════════════════════════════════════════════════
ℹ Story: US-015 - Implement user dashboard
ℹ Overall Progress: [████████░░░░] 40% (8/20 stories)
════════════════════════════════════════════════════════════

▶ Stage 3/5: Implementation
  ├─ Work time: 8m 42s
  ├─ Wait time: 1m 15s (API retry backoff)
  └─ Running Claude Code... (attempt 2/4)

▶ Stage 4/5: Quality Validation
  ├─ Typecheck: ✓ Passed (2m 14s)
  ├─ Lint: ✓ Passed (0m 45s)
  └─ Test: ⟳ Running... (1m 32s)

════════════════════════════════════════════════════════════
```

**Display Characteristics:**
- Main stage shows overall progress (Stage N/5)
- Sub-stages indent below with tree characters (├─, └─)
- Split timers show work time vs wait time separately
- Status icons: ▶ (running), ✓ (passed), ✗ (failed), ⟳ (retrying)
- Updates overwrite previous sub-stage lines (hierarchical updates)
- Terminal scrollback preserves completed stages

### Timer Behavior: Split Work/Wait

**Work Time** - Counts only active operations:
- Claude execution time
- Quality check runtime
- Git operations

**Wait Time** - Counts idle periods:
- API retry backoff delays (lines 564-566: exponential backoff)
- User prompt responses (line 478: choice prompts)
- Rate limit cooldowns

**Implementation:**
- Track `work_start_time` and `wait_start_time` separately
- Pause work timer during wait periods
- Resume work timer when operation continues
- Display format: `Work: 8m 42s | Wait: 1m 15s`

## Technical Approach

### Code Modifications

#### 1. Stage Display Functions (New: lib/stage-display.sh)

```bash
# lib/stage-display.sh

# Global stage tracking
CURRENT_STAGE=""
STAGE_START_TIME=0
WORK_ELAPSED=0
WAIT_ELAPSED=0
TIMER_MODE="work"  # "work" or "wait"

# Initialize stage display
init_stage_display() {
    CURRENT_STAGE=""
    STAGE_START_TIME=$(date +%s)
    WORK_ELAPSED=0
    WAIT_ELAPSED=0
    TIMER_MODE="work"
}

# Start a new main stage
start_stage() {
    local stage_num=$1
    local stage_name=$2
    CURRENT_STAGE="$stage_name"
    STAGE_START_TIME=$(date +%s)
    echo ""
    log_info "Stage $stage_num/5: $stage_name"
}

# Update sub-stage status
update_substage() {
    local substage_name=$1
    local status=$2  # "running", "passed", "failed"
    local elapsed=$3

    local icon
    case $status in
        running) icon="⟳" ;;
        passed) icon="✓" ;;
        failed) icon="✗" ;;
    esac

    echo "  ├─ $substage_name: $icon $status ($elapsed)"
}

# Toggle between work and wait timers
switch_to_wait_mode() {
    if [ "$TIMER_MODE" = "work" ]; then
        local now=$(date +%s)
        WORK_ELAPSED=$((WORK_ELAPSED + now - STAGE_START_TIME))
        TIMER_MODE="wait"
        STAGE_START_TIME=$now
    fi
}

switch_to_work_mode() {
    if [ "$TIMER_MODE" = "wait" ]; then
        local now=$(date +%s)
        WAIT_ELAPSED=$((WAIT_ELAPSED + now - STAGE_START_TIME))
        TIMER_MODE="work"
        STAGE_START_TIME=$now
    fi
}

# Get current elapsed time for display
get_elapsed_display() {
    local now=$(date +%s)
    local current_elapsed=0

    if [ "$TIMER_MODE" = "work" ]; then
        current_elapsed=$((WORK_ELAPSED + now - STAGE_START_TIME))
    else
        current_elapsed=$WORK_ELAPSED
    fi

    local wait_display=""
    if [ $WAIT_ELAPSED -gt 0 ]; then
        wait_display=" | Wait: $(format_duration $WAIT_ELAPSED)"
    fi

    echo "Work: $(format_duration $current_elapsed)$wait_display"
}
```

#### 2. Ralph Loop Integration Points

**ralph-loop.sh modifications:**

```bash
# Line 648: After initialization
source "$SCRIPT_DIR/lib/stage-display.sh"
init_stage_display

# Line 710: Story selection stage
start_stage 1 "Prerequisites & Initialization"
update_substage "Git checks" "running" ""
check_git || exit 1
update_substage "Git checks" "passed" "0m 2s"

update_substage "Dependency validation" "running" ""
check_prerequisites || exit 1
update_substage "Dependency validation" "passed" "0m 1s"

# Line 746: Context loading
start_stage 2 "Story Selection & Context Loading"
current_story=$(get_current_story_id)
update_substage "Parse prd.json" "passed" "0m 1s"
update_substage "Read progress.txt" "passed" "0m 2s"

# Line 577: Before Claude execution
start_stage 3 "Implementation"
update_substage "Claude execution" "running" "$(get_elapsed_display)"

# Wrap Claude execution with retry detection
retry_result=$(retry_claude_command "$iteration_prompt" "$output_file")
retry_count=$(echo "$retry_result" | cut -d: -f1)
exit_code=$(echo "$retry_result" | cut -d: -f2)

# Line 849: After Claude execution
if [ $exit_code -eq 0 ]; then
    update_substage "Claude execution" "passed" "$(get_elapsed_display)"
else
    update_substage "Claude execution" "failed" "$(get_elapsed_display)"
fi

# Line 887: Quality checks stage
start_stage 4 "Quality Validation"
parse_and_run_quality_checks "$output_file"

# Line 904: Progress update stage
start_stage 5 "Progress Update"
update_substage "Update prd.json" "running" ""
# ... existing logic ...
update_substage "Update prd.json" "passed" "0m 1s"
```

#### 3. Quality Check Parser (New function)

```bash
# Parse Claude output for quality check execution
parse_and_run_quality_checks() {
    local output_file=$1
    local checks=$(jq -r '.qualityChecks[]' "$PRD_FILE")

    while IFS= read -r check; do
        local check_name=$(echo "$check" | sed 's/npm run //')
        update_substage "$check_name" "running" "$(get_elapsed_display)"

        # Detect if check ran and its result from Claude output
        if grep -q "$check" "$output_file"; then
            if grep -A5 "$check" "$output_file" | grep -qi "error\|fail"; then
                update_substage "$check_name" "failed" "$(get_elapsed_display)"
            else
                update_substage "$check_name" "passed" "$(get_elapsed_display)"
            fi
        else
            update_substage "$check_name" "skipped" "0m 0s"
        fi
    done <<< "$checks"
}
```

#### 4. Retry Logic Enhancement

```bash
# Modify retry_claude_command (line 553) to show retry status
retry_claude_command() {
    # ... existing setup ...

    while [ $attempt -le $MAX_API_RETRIES ]; do
        update_substage "Claude Code execution" "running" "attempt $attempt/$MAX_API_RETRIES"

        # Execute command
        claude --dangerously-skip-permissions "$prompt_file" 2>&1 | tee "$output_file"
        exit_code=${PIPESTATUS[0]}

        if [ $exit_code -eq 0 ]; then
            return
        fi

        # API error detected - switch to wait mode
        switch_to_wait_mode

        # Calculate backoff
        wait_time=$((2 ** (attempt - 1)))
        update_substage "Rate limit cooldown" "running" "waiting ${wait_time}s"
        sleep $wait_time

        switch_to_work_mode
        attempt=$((attempt + 1))
    done
}
```

#### 5. User Prompt Timer Handling

```bash
# Modify user prompt sections (line 478) to pause timers
prompt_user_for_action() {
    switch_to_wait_mode

    echo ""
    log_warning "Quality checks have failed $quality_check_failures consecutive times."
    echo ""
    echo "What would you like to do?"
    read -p "Choice [r/s/c/a]: " -n 1 -r

    switch_to_work_mode
}
```

### Integration with Existing Code

**Files to Modify:**
1. **ralph-loop.sh** (990 lines) - Main integration points
2. **lib/stage-display.sh** (NEW, ~200 lines) - Stage display functions
3. **lib/AGENTS.md** - Document stage display patterns

**Unchanged Files:**
- prd.json schema (no changes needed)
- progress.txt format (no changes needed)
- .ralph-stats.json (no persistence per requirements)
- CLAUDE.md instructions (agent behavior unchanged)

**Testing Strategy:**
1. Unit test stage display functions in isolation
2. Integration test with mock Claude execution
3. End-to-end test with actual Ralph loop iteration
4. Performance test with 20+ iteration session

### Error Handling

**Stage Transition Failures:**
- If stage timer calculation fails, fall back to total elapsed time
- Log error but continue execution
- Display warning: "⚠ Stage timing unavailable"

**Display Rendering Issues:**
- If terminal doesn't support UTF-8, use ASCII fallbacks: `>` (running), `+` (passed), `-` (failed)
- Detect terminal width, truncate long substage names if needed
- Gracefully handle terminal resize during execution

**Quality Check Parsing Failures:**
- If can't detect check results from output, show "unknown" status
- Continue to next check
- Log warning in output

## Acceptance Criteria

### Functional Requirements

- [ ] **Stage Display**: All 5 main stages display clearly during iteration
  - [ ] Stage 1: Prerequisites & Initialization
  - [ ] Stage 2: Story Selection & Context Loading
  - [ ] Stage 3: Implementation (with Claude execution substage)
  - [ ] Stage 4: Quality Validation (with per-check substages)
  - [ ] Stage 5: Progress Update

- [ ] **Sub-Stage Visibility**: Individual operations show status within main stages
  - [ ] Git checks substage
  - [ ] Dependency validation substage
  - [ ] Claude execution substage
  - [ ] Each quality check as separate substage (typecheck, lint, test)
  - [ ] API retry attempts substage

- [ ] **Split Timers**: Work and wait time displayed separately
  - [ ] Work time counts active operations
  - [ ] Wait time counts API retries, user prompts, sleeps
  - [ ] Format: "Work: 8m 42s | Wait: 1m 15s"

- [ ] **Status Icons**: Clear visual indicators for each state
  - [ ] ▶ Running
  - [ ] ✓ Passed/Success
  - [ ] ✗ Failed/Error
  - [ ] ⟳ Retrying
  - [ ] ASCII fallback for non-UTF-8 terminals

- [ ] **Hierarchical Display**: Main stage with updating substages below
  - [ ] Main stage uses log_info styling
  - [ ] Substages indent with tree characters (├─, └─)
  - [ ] Substages update in place without scrolling excessively

### Non-Functional Requirements

- [ ] **Performance**: Stage updates add < 50ms overhead per iteration
- [ ] **Compatibility**: Works on macOS (primary) and Linux
- [ ] **Terminal Safety**: Handles terminal resize gracefully
- [ ] **Scrollback**: Completed stages preserved in terminal history
- [ ] **Interruption**: Ctrl+C shows last active stage before exit

### Quality Gates

- [ ] **Shellcheck**: All bash scripts pass shellcheck validation
- [ ] **Manual Testing**: Test across 3 different story types (simple, complex, error-prone)
- [ ] **Integration Test**: Verify with full Ralph loop session (10+ iterations)
- [ ] **Documentation**: Update GUIDE.md with stage interpretation guide

## Success Metrics

### User Experience Metrics

**Time to Understanding** (qualitative)
- User can identify current operation within 3 seconds of looking at terminal
- User can distinguish "working" vs "waiting" vs "stuck" states
- User knows when safe to interrupt (between stages)

**Error Diagnosis Speed** (measurable)
- Failed quality check visible immediately (no scrolling required)
- Which check failed shown in substage: "lint: ✗ Failed (2m 14s)"
- Reduces time to identify bottlenecks from "unknown" to stage-level precision

**Perceived Responsiveness** (qualitative)
- Stage transitions provide feedback that system is progressing
- Split timers show actual work vs wait, improving time perception
- Hierarchical updates feel more responsive than static progress bar

### Technical Metrics

**Implementation Overhead**
- Stage display adds < 50ms per stage transition (< 500ms per iteration)
- Memory usage increase < 1MB for stage tracking variables
- No additional disk I/O (terminal only, no persistence)

**Code Quality**
- Stage display functions isolated in lib/stage-display.sh (~200 lines)
- Ralph loop integration points clearly marked with comments
- Shellcheck validation passes with zero warnings

## Dependencies & Risks

### Dependencies

**Internal:**
- ralph-loop.sh existing functions (retry_claude_command, get_current_story_id)
- Existing log functions (log_info, log_success, log_error, log_warning)
- prd.json qualityChecks array format
- bash utilities: date, grep, jq

**External:**
- Terminal with ANSI color support (macOS Terminal, iTerm2, Linux terminals)
- UTF-8 support for tree characters (with ASCII fallback)
- Bash 4.0+ for associative arrays (if needed for stage state)

### Risks

**Risk 1: Quality Check Detection Unreliable**
- **Issue**: Parsing Claude output for individual check results may be fragile
- **Likelihood**: Medium - Claude output format could change
- **Impact**: High - Core feature relies on showing per-check status
- **Mitigation**:
  - Implement robust pattern matching with multiple fallback patterns
  - If detection fails, show "unknown" status and continue
  - Document known patterns in code comments for future updates

**Risk 2: Terminal Compatibility**
- **Issue**: Some terminals may not support UTF-8 tree characters or ANSI codes
- **Likelihood**: Low - Most modern terminals support these
- **Impact**: Low - Cosmetic issue, functionality unaffected
- **Mitigation**:
  - Detect terminal capabilities at startup
  - Provide ASCII fallback: `>` (running), `+` (passed), `-` (failed)
  - Use simple indentation instead of tree characters if needed

**Risk 3: Performance Overhead**
- **Issue**: Frequent timer calculations and display updates could slow iterations
- **Likelihood**: Low - Simple arithmetic and string operations
- **Impact**: Medium - Would defeat purpose if adds noticeable delay
- **Mitigation**:
  - Benchmark stage display functions in isolation
  - Cache formatted durations for 1s intervals (no need to recalculate)
  - Profile full Ralph loop session, ensure < 1% overhead

**Risk 4: Claude Output Parsing Complexity**
- **Issue**: Can't reliably parse Claude's internal operations from output stream
- **Likelihood**: High - Claude output is designed for display, not machine parsing
- **Impact**: Medium - Limits sub-stage visibility within Claude execution
- **Mitigation**:
  - Accept limitation: Show Claude execution as single substage with timer
  - Focus visibility on Ralph-level operations (quality checks, git, etc.)
  - Document that detailed Claude operations remain opaque (expected)

**Risk 5: Race Conditions with Timers**
- **Issue**: Switch between work/wait modes could have timing edge cases
- **Likelihood**: Low - Simple state machine with clear transitions
- **Impact**: Low - Worst case: slightly inaccurate time attribution
- **Mitigation**:
  - Use atomic timer mode switches (work ↔ wait)
  - Test edge cases: rapid retries, multiple user prompts
  - Accept minor timing inaccuracies (< 1s) as acceptable

## References & Research

### Internal References

**Ralph Loop Architecture:**
- ralph-loop.sh:577 - Claude execution (main integration point)
- ralph-loop.sh:244-272 - Existing progress bar display
- ralph-loop.sh:400-423 - Quality check failure detection
- ralph-loop.sh:553-645 - API retry logic with exponential backoff
- ralph-loop.sh:68-85 - Duration formatting function (reuse)
- ralph-loop.sh:43-48 - Color definitions (BLUE, GREEN, YELLOW, RED, NC)

**Existing Patterns:**
- lib/learning.sh:34-40 - Logging pattern with timestamps
- lib/check.sh - Validation patterns
- CLAUDE.md:29-44 - Quality checks workflow documentation

**State Tracking:**
- .ralph-stats.json - Session statistics (completed/failed stories)
- prd.json - qualityChecks array definition
- progress.txt - Iteration history (no changes needed)

### External References

**CLI Progress Best Practices:**
- npm: Hierarchical stage display with substeps
- cargo: Per-crate compilation progress with timing
- git: Operation stages (Counting objects, Compressing, Writing)

**Bash Progress Techniques:**
- ANSI escape codes for cursor positioning
- UTF-8 box drawing characters: ═ ━ ├ └ │
- Status icons: ▶ ✓ ✗ ⟳

**Terminal Compatibility:**
- tput for terminal capability detection
- ASCII fallbacks for limited terminals
- ANSI color code reference: `\033[0;34m` (blue), `\033[0;32m` (green)

### Related Work

**Similar Implementations:**
- Phase 6 build script (phases/6-build.sh:244) mentions monitoring with `tail -f progress.txt`
- Learning management (lib/learning.sh) shows operation progress with log functions
- Existing progress bar (ralph-loop.sh:244-272) provides high-level story progress

**Documentation:**
- GUIDE.md - Workflow overview (will need update with stage guide)
- docs/FAQ.md - Should add "How to interpret Ralph stages" section
- CLAUDE.md - Agent instructions (no changes needed - agent behavior unchanged)

---

## Implementation Checklist

### Phase 1: Core Stage Display (2-3 hours)
- [x] Create lib/stage-display.sh with stage tracking functions
- [x] Implement init_stage_display, start_stage, update_substage
- [x] Add split timer functions (switch_to_work_mode, switch_to_wait_mode)
- [ ] Test stage display functions in isolation (shellcheck validation)

### Phase 2: Ralph Loop Integration (3-4 hours)
- [x] Add stage display sourcing to ralph-loop.sh
- [x] Integrate Stage 1: Prerequisites & Initialization (line 648)
- [x] Integrate Stage 2: Story Selection & Context Loading (line 746)
- [x] Integrate Stage 3: Implementation (line 577, before/after Claude)
- [x] Integrate Stage 5: Progress Update (line 904)

### Phase 3: Quality Check Enhancement (2-3 hours)
- [x] Implement parse_and_run_quality_checks function
- [x] Integrate Stage 4: Quality Validation (line 887)
- [x] Parse Claude output for per-check status
- [ ] Test with intentional check failures

### Phase 4: Timer Management (2 hours)
- [x] Add timer pause to retry_claude_command (line 553)
- [x] Add timer pause to user prompt sections (line 478)
- [ ] Verify split timer accuracy across full iteration
- [ ] Test edge cases (rapid retries, long waits)

### Phase 5: Polish & Testing (2-3 hours)
- [x] Add ASCII fallback for non-UTF-8 terminals
- [ ] Handle terminal resize gracefully
- [ ] Test Ctrl+C interruption (show last active stage)
- [x] Verify scrollback preserves completed stages
- [ ] Run full Ralph loop session (10+ iterations)

### Phase 6: Documentation (1-2 hours)
- [x] Update GUIDE.md with stage interpretation guide
- [ ] Add "Monitoring Ralph Progress" section to docs/FAQ.md
- [ ] Update lib/AGENTS.md with stage display patterns
- [ ] Add code comments explaining stage integration points

**Total Estimated Effort:** 12-17 hours

---

## Example Usage

### Before (Current State)
```
ℹ Story: US-015 - Implement user dashboard
Overall Progress: [████████░░░░] 40% (8/20)

[... 10 minutes of Claude output scrolling ...]

✗ Quality checks failed
```

### After (With Feature)
```
════════════════════════════════════════════════════════════
ℹ Story: US-015 - Implement user dashboard
ℹ Overall Progress: [████████░░░░] 40% (8/20 stories)
════════════════════════════════════════════════════════════

✓ Stage 1/5: Prerequisites & Initialization (0m 3s)
  ├─ Git checks: ✓ Passed (0m 2s)
  └─ Dependency validation: ✓ Passed (0m 1s)

✓ Stage 2/5: Story Selection & Context Loading (0m 3s)
  ├─ Parse prd.json: ✓ Passed (0m 1s)
  └─ Read progress.txt: ✓ Passed (0m 2s)

✓ Stage 3/5: Implementation (10m 27s)
  ├─ Work time: 8m 42s
  ├─ Wait time: 1m 45s (API retry backoff)
  └─ Claude execution: ✓ Passed (attempt 2/4)

▶ Stage 4/5: Quality Validation
  ├─ Typecheck: ✓ Passed (2m 14s)
  ├─ Lint: ✓ Passed (0m 45s)
  └─ Test: ⟳ Running... (1m 32s)

════════════════════════════════════════════════════════════
```

User can now:
- See test suite is currently running (not hung)
- Know implementation took 8m 42s work + 1m 45s wait
- Understand Claude needed 2 retry attempts
- See typecheck and lint already passed

