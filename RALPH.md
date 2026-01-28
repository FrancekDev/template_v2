# Ralph: Autonomous Build Loop

Ralph is the autonomous build system (Phase 6) of the Claude Build Workflow template. It's a loop that runs Claude Code iteratively to implement user stories from a PRD, one story at a time, with quality checks and learning capture between iterations.

## Table of Contents

- [What is Ralph?](#what-is-ralph)
- [How Ralph Works](#how-ralph-works)
- [Architecture](#architecture)
- [Usage](#usage)
- [Failure Handling](#failure-handling)
- [Troubleshooting](#troubleshooting)
- [Example prd.json](#example-prdjson)

## What is Ralph?

Ralph (named after the autonomous build loop) is a bash script that:

1. **Reads** your product requirements from `prd.json`
2. **Selects** the highest priority incomplete user story
3. **Implements** the story using Claude Code
4. **Validates** with quality checks (typecheck, lint, test)
5. **Commits** changes when checks pass
6. **Learns** by capturing insights to `progress.txt`
7. **Repeats** until all stories are complete or max iterations reached

Each iteration has **completely fresh context** - the agent doesn't remember previous iterations. Memory comes from:

- **Git history** - committed code from previous stories
- **progress.txt** - learnings and patterns discovered
- **prd.json** - task completion status (passes: true/false)

## How Ralph Works

### The Loop Cycle

```
┌─────────────────────────────────────────────────────┐
│  1. Read prd.json + progress.txt                    │
│     (Agent gets context from git, docs, files)      │
└───────────────┬─────────────────────────────────────┘
                │
┌───────────────▼─────────────────────────────────────┐
│  2. Pick Highest Priority Story (passes: false)     │
│     (Agent analyzes priorities and dependencies)    │
└───────────────┬─────────────────────────────────────┘
                │
┌───────────────▼─────────────────────────────────────┐
│  3. Implement Story                                 │
│     (Agent writes code, tests, documentation)       │
└───────────────┬─────────────────────────────────────┘
                │
┌───────────────▼─────────────────────────────────────┐
│  4. Run Quality Checks                              │
│     (typecheck, lint, test - per tech stack)        │
└───────────────┬─────────────────────────────────────┘
                │
        ┌───────┴────────┐
        │                │
    ✓ Pass           ✗ Fail
        │                │
        │     ┌──────────▼────────────┐
        │     │  Agent fixes issues   │
        │     │  and retries checks   │
        │     └──────────┬────────────┘
        │                │
        │                └─────────┐
┌───────▼────────────────────────┐ │
│  5. Commit + Update Docs       │ │
│     (git commit + progress.txt)│ │
└───────┬────────────────────────┘ │
        │                          │
┌───────▼────────────────────────┐ │
│  6. Mark Story Complete        │ │
│     (passes: true in prd.json) │ │
└───────┬────────────────────────┘ │
        │                          │
┌───────▼────────────────────────┐ │
│  7. Check Completion           │ │
│     All stories done?          │ │
└───────┬────────────────────────┘ │
        │                          │
    ┌───┴───┐                      │
    │       │                      │
  Yes      No ─────────────────────┘
    │       │
    │   ┌───▼──────────────────────┐
    │   │  Start Next Iteration    │
    │   │  (fresh context)         │
    │   └──────────────────────────┘
    │
┌───▼───────────────────────┐
│  <promise>COMPLETE</promise>│
│  Exit successfully        │
└───────────────────────────┘
```

### Fresh Context Approach

**Critical Design Decision:** Each iteration starts with **completely fresh context**.

**Why?**

- Prevents context accumulation and token bloat
- Ensures agent relies on committed code (git) and documented learnings (progress.txt)
- Forces good documentation practices (if it's not documented, next iteration won't know it)
- Simulates real team handoffs (like different developers working on stories)

**How?**

```bash
# Kill any existing Claude processes (line 133)
pkill -f "claude" 2>/dev/null || true
sleep 1

# Create iteration-specific prompt (lines 137-152)
cat > "$iteration_prompt" <<EOF
# Iteration $iteration - FRESH CONTEXT

**IMPORTANT:** You are starting a NEW iteration with COMPLETELY FRESH CONTEXT.
You do NOT remember anything from previous iterations in this loop.

Your ONLY memory comes from:
- **Git commits** - Previous story implementations
- **progress.txt** - Learnings and patterns discovered
- **prd.json** - Task completion status
EOF
```

**Trade-offs:**

- ✓ Prevents unbounded context growth
- ✓ Forces good documentation habits
- ✓ Simulates real team dynamics
- ⚠️ Kills ALL Claude processes (could affect other sessions)
- ⚠️ Agent re-reads context files each iteration (slower but more reliable)

### Story Selection and Dependency Resolution

**How Ralph Picks the Next Story:**

Ralph uses the `get_current_story_id()` function to intelligently select which user story to implement next. The selection criteria (in order of importance):

1. **Status**: Story must have `passes: false` (not yet complete)
2. **Dependencies**: All dependencies must have `passes: true`
3. **Priority**: Among eligible stories, pick highest priority

**Priority Ranking:**
- `high` = 0 (implemented first)
- `medium` = 1 (implemented second)
- `low` = 2 (implemented last)

**Dependency Checking:**

Before selecting a story, Ralph verifies that all items in the `dependencies` array have been completed:

```bash
# Story US-020 depends on US-010
{
  "id": "US-020",
  "dependencies": ["US-010"],
  "passes": false
}

# US-020 will NOT be selected until US-010 has passes: true
```

**Example Selection Logic:**

Given these stories:
```json
[
  {"id": "US-010", "priority": "medium", "dependencies": [], "passes": false},
  {"id": "US-020", "priority": "high", "dependencies": ["US-010"], "passes": false},
  {"id": "US-030", "priority": "high", "dependencies": [], "passes": false}
]
```

**Selection order:**
1. First iteration: **US-030** (high priority, no dependencies)
2. After US-030 completes: **US-010** (medium priority, no dependencies)
3. After US-010 completes: **US-020** (high priority, US-010 now complete)

**Why This Matters:**

- Prevents implementing stories that depend on unfinished work
- Ensures code builds on stable foundations
- Avoids wasted iterations on blocked stories
- Respects architectural dependencies

## Autonomous Operation & Permissions

Ralph Loop is designed for **fully autonomous** operation without permission prompts, using the `--dangerously-skip-permissions` CLI flag.

### Why Skip Permission Checks?

**The Problem:**
- Each Ralph iteration spawns a fresh Claude Code process
- Some operations (file edits, git commands, bash execution) normally require permission approval
- Manual permission prompts break the autonomous workflow
- This defeats the purpose of an unattended build loop

**The Solution:**
Ralph uses `--dangerously-skip-permissions` flag in ralph-loop.sh (line 306):

```bash
claude --dangerously-skip-permissions "$iteration_prompt" 2>&1 | tee "$output_file"
```

This bypasses all permission checks, allowing the loop to run completely unattended.

### Is This Safe?

**Yes, for local development with git tracking.** Here's why:

**Safety Mechanisms:**
- ✅ **Git tracking** - Every change is committed with full audit trail
- ✅ **Quality checks** - Code validated before commit (typecheck, lint, test)
- ✅ **Scoped operations** - All work confined to project directory
- ✅ **Easy rollback** - `git reset --hard HEAD~1` to undo any change
- ✅ **Per-story commits** - Granular control over what to keep/revert
- ✅ **Local development** - You're running your own code, not untrusted code

**Git Provides the Safety Net:**
Every single change Ralph makes is:
1. Committed to git with descriptive message
2. Tagged with story ID for traceability
3. Individually revertable
4. Fully inspectable via `git log` and `git diff`

**Example git log:**
```bash
git log --oneline -5
# a1b2c3d feat: US-005 Add user authentication
# e4f5g6h feat: US-004 Create database schema
# i7j8k9l feat: US-003 Setup project structure
```

Each commit is a complete, tested unit of work. If something goes wrong, you can:
```bash
# Undo last story
git reset --hard HEAD~1

# Undo last 3 stories
git reset --hard HEAD~3

# See what changed
git diff HEAD~1
```

### When NOT to Use This Approach

**⚠️ Do NOT use `--dangerously-skip-permissions` for:**

1. **CI/CD pipelines** - Use restrictive permissions instead
2. **Running untrusted code** - Always review code from others first
3. **Production deployments** - Require explicit approvals
4. **Shared development environments** - Other users' work could be affected
5. **Public/open repositories** - Where malicious PRs could be run

**Ralph is designed for:**
- ✅ Local development on your own machine
- ✅ Git-tracked projects (everything is reversible)
- ✅ Trusted code generation (you wrote the PRD)
- ✅ Unattended building (overnight runs, batch processing)

### Alternative Approaches

If you prefer more control, you can modify ralph-loop.sh to use granular permissions:

**Option 1: Use default permissions (manual approval)**
```bash
# Edit ralph-loop.sh line 306:
claude "$iteration_prompt" 2>&1 | tee "$output_file"
```

This will prompt you for approvals, breaking autonomous operation but giving you control.

**Option 2: Configure .claude/settings.local.json**
```json
{
  "permissionMode": "default",
  "allowedBashCommands": ["npm*", "git*", "jq*"],
  "allowedDirectories": ["/path/to/your/project"]
}
```

Then use:
```bash
# Edit ralph-loop.sh line 306:
claude --permission-mode default "$iteration_prompt" 2>&1 | tee "$output_file"
```

**Note:** Option 2 still requires some manual intervention and doesn't provide true autonomous operation.

### Troubleshooting Permission Issues

**If you see permission prompts despite the flag:**

1. **Verify the flag is in ralph-loop.sh:**
   ```bash
   grep "dangerously-skip-permissions" ralph-loop.sh
   # Should show line 306 with the flag
   ```

2. **Check Claude Code version:**
   ```bash
   claude --version
   # Ensure you have a version that supports this flag
   ```

3. **Test with a simple command:**
   ```bash
   claude --dangerously-skip-permissions "Read the README.md file"
   # Should execute without prompts
   ```

**If you want to restore permission checks:**
```bash
# Edit ralph-loop.sh line 306, remove the flag:
claude "$iteration_prompt" 2>&1 | tee "$output_file"
```

### Security Context

**What you're allowing:**
- File read/write operations in project directory
- Git commands (add, commit, status, log)
- Quality check commands (npm, pytest, etc.)
- Code generation and modification

**What you're NOT allowing:**
- System-wide changes (sudo operations)
- Network access to external services (unless your project requires it)
- Modification of files outside project directory
- Installation of system packages (unless in your quality checks)

**The trust model:**
- You trust Claude Code with the same permissions you'd have when coding manually
- All operations are logged via git commits
- You review commits after each session
- You can rollback anything unwanted

**Think of it like:**
Giving Claude Code the same permissions you'd give a teammate working on a branch. They can:
- Write code
- Run tests
- Commit changes

They cannot:
- Merge to main without your review
- Delete the repository
- Access files outside the project

You review their commits and decide what to merge, just like reviewing a PR.

## Architecture

### File Structure

```
template_v2/
├── ralph-loop.sh           # Main loop script
├── CLAUDE.md               # Agent instructions (read each iteration)
├── prd.json                # Task list with completion status
├── progress.txt            # Learnings captured between iterations
├── .last-branch            # Tracks current branch for archiving
├── .template-config        # Tech stack configuration
├── phases/
│   └── 6-build.sh          # Phase 6: PRD → prd.json → Ralph loop
├── lib/
│   ├── capture-learning.sh # Helper to format progress.txt entries
│   ├── review-learnings.sh # Review and approve learnings
│   ├── apply-learnings.sh  # Apply approved learnings to skills
│   └── update-quality-checks.sh # Configure checks per tech stack
└── archive/                # Archived progress from previous branches
```

### Key Components

#### 1. ralph-loop.sh

**Configuration Variables:**

- `MAX_ITERATIONS` (default: 10) - Maximum loop iterations before timeout
- `MAX_STORIES` (default: 999) - Maximum stories to complete this run
- `PRD_FILE` (prd.json) - Task list
- `PROGRESS_FILE` (progress.txt) - Learning log
- `PROMPT_FILE` (CLAUDE.md) - Agent instructions

**Functions:**

- `check_prerequisites()` - Validates required files exist
- `archive_if_needed()` - Archives progress when branch changes
- `count_completed_stories()` - Counts stories with passes: true
- `get_current_story_id()` - Selects highest priority story with all dependencies met
- `get_prd_mtime()` - Gets prd.json modification timestamp (for progress detection)
- `prompt_user_action()` - Prompts user after consecutive failures (retry/skip/abort)
- `main()` - Main loop logic

**Loop Logic (lines 121-208):**

```bash
for iteration in $(seq 1 "$MAX_ITERATIONS"); do
    # 1. Kill existing Claude processes (fresh context)
    pkill -f "claude" 2>/dev/null || true

    # 2. Create iteration-specific prompt
    # 3. Run Claude Code with prompt
    claude "$iteration_prompt" 2>&1 | tee "$output_file"

    # 4. Check for completion signal
    if grep -q "<promise>COMPLETE</promise>" "$output_file"; then
        exit 0  # Success!
    fi

    # 5. Check if enough stories completed
    # 6. Continue to next iteration
done
```

#### 2. prd.json

**Structure:**

```json
{
  "project": "Project Name",
  "version": "1.0",
  "qualityChecks": ["npm run typecheck", "npm run lint", "npm test"],
  "userStories": [
    {
      "id": "US-001",
      "title": "Story Title",
      "description": "What needs to be done",
      "priority": "high",
      "complexity": "medium",
      "passes": false,
      "acceptanceCriteria": ["Criterion 1", "Criterion 2"],
      "dependencies": ["US-002"],
      "category": "feature"
    }
  ]
}
```

**Key Fields:**

- `passes` - Boolean flag: false = todo, true = completed
- `priority` - high/medium/low (agent picks highest priority first)
- `complexity` - simple/medium/complex (informational)
- `dependencies` - Array of story IDs that must complete first
- `acceptanceCriteria` - List of requirements for story completion

#### 3. progress.txt

**Format:**

```markdown
# Progress Log

Started: YYYY-MM-DD

## Codebase Patterns

### Architecture

(General patterns go here)

---

## Iteration History

## [US-001] - Story Title

**Date**: YYYY-MM-DD HH:MM
**Status**: ✓ Complete

### What Was Done

- Concrete implementation details
- Files modified: src/foo.ts, tests/foo.test.ts

### Learnings for Future Iterations

- Patterns discovered (e.g., "API calls use axios with retry logic")
- Gotchas encountered (e.g., "State updates require wrapping in useCallback")
- Useful context (e.g., "Database connection pool is initialized in db.ts")
```

**Purpose:**

- Acts as agent memory across iterations
- Captures patterns, gotchas, and architectural decisions
- Helps future iterations avoid mistakes
- Can be consolidated into AGENTS.md files

#### 4. CLAUDE.md

Contains instructions for the autonomous agent:

1. Read context files (prd.json, progress.txt)
2. Select highest priority incomplete story
3. Implement the story
4. Run quality checks
5. Update documentation (progress.txt, AGENTS.md)
6. Commit changes
7. Mark story complete
8. Signal completion if all stories done

See CLAUDE.md for full instructions.

## Enhanced Output Features

Ralph Loop now includes comprehensive progress visualization and end-of-run reporting to provide better visibility during autonomous story execution.

### Progress Visualization

**Story Header with Context:**
```
════════════════════════════════════════════════════════════
ℹ Story: US-026 - Handle Disk Space and Resource Limits
ℹ Iteration: 1/10
Story duration so far: 2m 15s
Overall Progress: [███████░░░░░░░░░░░░░░░░░░░░░░░░░░] 15% (5/33)
Time remaining (estimate): 18m 30s
════════════════════════════════════════════════════════════
```

**What You See:**
- **Story ID and Title**: Full context about current work
- **Iteration Counter**: Current iteration / Max iterations for this story
- **Story Duration**: How long this specific story has been running
- **Progress Bar**: Visual representation of overall completion (50-char width)
- **Time Estimate**: Projected remaining time based on average story duration

**Progress Bar Details:**
- 50-character width with █ (filled) and ░ (empty) blocks
- Percentage and count display: `15% (5/33)`
- Updates dynamically as stories complete

### End-of-Run Summary Report

When Ralph Loop completes (all stories done, max stories reached, or manual completion), it displays a comprehensive summary:

```
════════════════════════════════════════════════════════════
✓ BUILD SESSION COMPLETE
════════════════════════════════════════════════════════════

ℹ SESSION STATISTICS
Total session time: 1h 23m 15s
Stories completed: 5
Stories failed/skipped: 1
Average time per story: 16m 39s
Average iterations per story: 2

════════════════════════════════════════════════════════════
✓ COMPLETED STORIES (5)
════════════════════════════════════════════════════════════

  ✓ US-026: Handle Disk Space and Resource Limits
    Duration: 12m 30s | Iterations: 3
  ✓ US-029: Handle Progress File Corruption
    Duration: 18m 45s | Iterations: 2
  ✓ US-030: Handle Empty Build Scenarios
    Duration: 15m 20s | Iterations: 1
  ...

════════════════════════════════════════════════════════════
⚠ FAILED/SKIPPED STORIES (1)
════════════════════════════════════════════════════════════

  ✗ US-037: Complex Integration Test
    Reason: Skipped after 3 failures

════════════════════════════════════════════════════════════
Overall Progress:
[███████████████████████████████████░░░░░░░░░░] 70% (23/33)
════════════════════════════════════════════════════════════
```

**Summary Sections:**

1. **Session Statistics**: Total runtime, stories completed/failed, averages
2. **Completed Stories**: List of successfully implemented stories with timing
3. **Failed/Skipped Stories**: Stories that couldn't be completed with reasons
4. **Overall Progress**: Final progress bar showing project completion

### Session Statistics File

Ralph now maintains a `.ralph-stats.json` file during execution:

```json
{
  "session_start": 1738088400,
  "completed_stories": [
    {
      "id": "US-026",
      "title": "Handle Disk Space and Resource Limits",
      "duration": 750,
      "iterations": 3
    }
  ],
  "failed_stories": [
    {
      "id": "US-037",
      "title": "Complex Integration Test",
      "reason": "Skipped after 3 failures"
    }
  ],
  "iterations_per_story": {"US-026": 3},
  "time_per_story": {"US-026": 750}
}
```

**File Details:**
- Created automatically at session start
- Updated after each story completion/failure
- Used to generate end-of-run summary
- Automatically excluded from git (in `.gitignore`)
- Safe to delete between sessions

### Benefits

**Better Visibility:**
- See exactly which story is being worked on
- Track progress across multiple stories
- Understand time investment per story

**Planning:**
- Time estimates help schedule long builds
- Identify which stories take longest
- Adjust story complexity based on duration data

**Debugging:**
- Failed story list helps identify problem areas
- Duration data reveals bottlenecks
- Iteration counts show complexity

## Usage

### Basic Usage

```bash
# Complete all stories, max 10 iterations
./ralph-loop.sh

# Complete all stories, max 20 iterations
./ralph-loop.sh 20

# Complete 3 stories, max 20 iterations
./ralph-loop.sh 20 3

# Complete 1 story, max 10 iterations
./ralph-loop.sh 10 1
```

### Via Workflow (Recommended)

```bash
# Run complete workflow (phases 1-6)
./workflow.sh

# When you reach Phase 6:
# - Convert tasks/prd.md to prd.json
# - Configure quality checks for your tech stack
# - Launch Ralph loop

# Or run Phase 6 directly:
./phases/6-build.sh
```

### Stopping and Resuming

**Stop gracefully:**

- Ralph checks for completion after each iteration
- Use `./ralph-loop.sh 10 1` to complete one story then stop
- No way to interrupt mid-iteration (would leave inconsistent state)

**Resume:**

```bash
# Simply run again - it picks up where it left off
./ralph-loop.sh

# Why it works:
# - prd.json tracks completion with passes: true/false
# - Progress is committed to git after each story
# - Next iteration starts fresh and reads current state
```

### Branch Switching

When you switch git branches, Ralph automatically:

1. Detects branch change (compares with `.last-branch`)
2. Archives current progress to `archive/[branch]_[timestamp]/`
3. Resets progress.txt for new branch
4. Continues with fresh context

**Files archived:**

- prd.json
- progress.txt

**Archive location:**

```
archive/
├── main_20260121_180000/
│   ├── prd.json
│   └── progress.txt
└── feature-auth_20260121_190000/
    ├── prd.json
    └── progress.txt
```

## Failure Handling

### Quality Check Failures

**What happens:**

1. Agent implements story
2. Runs quality checks (per prd.json qualityChecks array)
3. If checks fail:
   - Agent sees failure output
   - CLAUDE.md instructs: "If checks fail → fix and repeat"
   - Agent fixes issues and re-runs checks
   - Repeats until checks pass OR iteration ends
4. Only commits if ALL checks pass

**If can't fix in one iteration:**

- Story remains marked `passes: false`
- Next iteration picks same story again
- Fresh context might help agent see the problem differently
- ⚠️ **No automatic detection of "stuck" state** (same story failing repeatedly)

**Manual intervention:**
If a story keeps failing across iterations:

1. Check quality check output in terminal
2. Manually fix the blocking issue
3. Run quality checks: `npm run typecheck && npm run lint && npm test`
4. Commit the fix
5. Manually update prd.json: set `passes: true` for the story
6. Restart Ralph loop

### Implementation Failures

**What happens:**

1. If Claude Code crashes or errors during implementation:
   - Output is captured to temporary file
   - Loop checks for `<promise>COMPLETE</promise>` signal
   - If not found, continues to next iteration
   - Story remains `passes: false`

2. Fresh context in next iteration:
   - Agent re-reads prd.json (same story still incomplete)
   - Agent re-reads progress.txt (no entry for failed story)
   - Agent re-reads git log (no commit for failed story)
   - Agent tries again with fresh perspective

**Retry behavior:**

- No explicit retry limit per story
- Implicit limit: MAX_ITERATIONS (default 10)
- If max iterations reached without completion: exit with error

**Manual recovery:**

```bash
# Check what story it was trying
jq '.userStories[] | select(.passes == false) | .id' prd.json | head -1

# Check progress.txt for any partial learnings
tail -50 progress.txt

# Manually implement or skip story:
# Option 1: Manually implement and mark complete
# Option 2: Mark story as passes: true to skip
jq '.userStories[0].passes = true' prd.json > tmp.json && mv tmp.json prd.json

# Resume loop
./ralph-loop.sh
```

### Max Iterations Reached

**What happens:**

```bash
# After MAX_ITERATIONS iterations without all stories complete
echo ""
log_error "════════════════════════════════════════════════════════════"
log_error "Max iterations ($MAX_ITERATIONS) reached without completion"
log_error "════════════════════════════════════════════════════════════"
exit 1
```

**Why it happens:**

- Story too complex for agent to complete in one iteration
- Quality checks consistently failing
- Dependencies blocking progress
- Story acceptance criteria unclear

**Resolution:**

1. Review incomplete stories:

   ```bash
   jq '.userStories[] | select(.passes == false)' prd.json
   ```

2. Increase max iterations and retry:

   ```bash
   ./ralph-loop.sh 20  # Double the iterations
   ```

3. Simplify story acceptance criteria:
   - Edit prd.json
   - Break complex story into smaller stories
   - Clarify vague acceptance criteria

4. Manually implement difficult stories:
   - Implement yourself
   - Commit changes
   - Mark `passes: true` in prd.json
   - Resume Ralph loop for remaining stories

### Network or API Failures

**What happens:**

- If Claude API is unavailable or rate-limited:
  - Claude Code command fails
  - Loop captures error in output
  - No explicit retry logic (limitation)
  - Iteration counted toward MAX_ITERATIONS

**Resolution:**

- Wait for API to recover
- Run loop again (iterations counter resets)
- Consider increasing MAX_ITERATIONS if frequent failures

**Future improvement:** Add exponential backoff retry (see US-022 in prd.json)

## Troubleshooting

### Common Issues

#### 1. "Error: prd.json not found"

**Cause:** Ralph loop requires prd.json to run.

**Solution:**

```bash
# Run Phase 6 first to create prd.json
./phases/6-build.sh

# Or create manually following the structure in this doc
```

#### 2. "Max iterations reached without completion"

**Cause:** Stories too complex or quality checks failing repeatedly.

**Diagnosis:**

```bash
# Check which stories are incomplete
jq '.userStories[] | select(.passes == false) | {id, title, priority}' prd.json

# Check recent progress
tail -100 progress.txt

# Check git log
git log --oneline -10
```

**Solution:**

- Increase iterations: `./ralph-loop.sh 20`
- Simplify story acceptance criteria
- Manually implement difficult stories
- Check quality check configuration

#### 3. Quality checks failing on valid code

**Cause:** Quality checks misconfigured for your tech stack.

**Solution:**

```bash
# Reconfigure for your tech stack
./lib/update-quality-checks.sh

# Or manually edit prd.json qualityChecks array
# Example for Node.js:
{
  "qualityChecks": [
    "npm run typecheck",
    "npm run lint",
    "npm test"
  ]
}
```

#### 4. Agent keeps implementing wrong story

**Cause:** Story priorities unclear or dependencies not marked correctly.

**Solution:**

```bash
# Edit prd.json to clarify priorities
# high > medium > low

# Add dependencies to block stories
{
  "id": "US-003",
  "dependencies": ["US-001", "US-002"]  # Must complete US-001 and US-002 first
}

# Restart loop
./ralph-loop.sh
```

#### 5. Progress.txt getting too large

**Cause:** Many iterations, verbose learnings.

**Solution:**

```bash
# Review and consolidate learnings
./lib/review-learnings.sh

# Apply approved learnings to AGENTS.md files
./lib/apply-learnings.sh

# Archive old entries
mv progress.txt progress-archive.txt
echo "# Progress Log" > progress.txt
echo "Started: $(date)" >> progress.txt

# Or see US-016 for automated consolidation (future feature)
```

#### 6. "pkill: command not found" or pkill affecting other processes

**Cause:** pkill not available on system, or kills unintended Claude processes.

**Solution:**

```bash
# Edit ralph-loop.sh, comment out line 133:
# pkill -f "claude" 2>/dev/null || true

# Note: This may cause context to persist between iterations
# (not the intended design but may work)
```

#### 7. Loop stops after one story

**Cause:** Multiple possible causes:

1. Using MAX_STORIES parameter
2. Per-story iteration limit reached
3. Story failing repeatedly without progress

**Diagnosis:**

```bash
# Check the log output for iteration status
# Look for: "Story US-XXX | Iteration X/MAX"

# Check if prd.json shows story incomplete
jq '.userStories[] | select(.passes == false) | {id, title}' prd.json

# Check for error patterns in recent commits
git log --oneline -5
```

**Solution:**

```bash
# If using MAX_STORIES parameter (intentional limit):
./ralph-loop.sh 10 1  # Stops after 1 story (by design)
./ralph-loop.sh 10    # Complete all stories (default)

# If per-story iteration limit reached:
./ralph-loop.sh 20    # Increase iterations per story

# If story failing repeatedly:
# - You'll be prompted after 2 consecutive failures
# - Choose: (r)etry, (s)kip story, or (a)bort
# - Consider breaking story into smaller pieces
```

**How Multi-Story Continuation Works (US-031):**

The Ralph loop now has sophisticated multi-story continuation:

- **Per-story iteration counter** resets when moving to next story
- Each story gets MAX_ITERATIONS attempts (not shared across stories)
- **Progress detection** via prd.json modification timestamp
- **Failure tracking** detects when no progress is made
- **User prompts** after 2 consecutive failures: retry, skip, or abort
- **Enhanced logging** shows story ID and iteration status

Example output:
```
Story: US-003 | Iteration 2/10
Progress detected: prd.json was modified
Iteration 2/10 - Story US-003 - Status: [success]

Story US-003 completed! Moving to next story.

Story: US-004 | Iteration 1/10
...
```

#### 8. Understanding iteration counters and progress tracking

**What changed in US-031:**

Ralph now tracks iterations **per story** rather than globally. This means:

- Each story gets its own iteration budget (MAX_ITERATIONS)
- Counter resets to 1 when moving to a new story
- Multiple stories can be completed in one run

**Key behaviors:**

1. **Exit code validation:** Claude command exit code checked (0=success, non-zero=error)
2. **Progress detection:** prd.json modification timestamp compared before/after
3. **Status tracking:** Each iteration logged as [success], [failed], or [no_progress]
4. **Consecutive failures:** After 2 failed attempts, you're prompted for action

**Example scenario:**

```bash
# Start with 3 incomplete stories (US-001, US-002, US-003)
./ralph-loop.sh 10 2  # Max 10 iterations per story, complete 2 stories

# What happens:
# - US-001: Iteration 1/10 -> success (counter: 1)
# - US-001: Complete! (prd.json modified, passes: true)
# - US-002: Iteration 1/10 -> success (counter resets!)
# - US-002: Iteration 2/10 -> success (counter: 2)
# - US-002: Complete!
# - Loop exits (2 stories completed)

# Next run continues from US-003:
./ralph-loop.sh 10
# - US-003: Iteration 1/10 -> ...
```

**Troubleshooting iteration issues:**

```bash
# If story uses all iterations without completing:
./ralph-loop.sh 20  # Increase per-story limit

# If no progress after 2 attempts, you'll see:
# "Story US-XXX has failed 2 consecutive times."
# "What would you like to do? (r/s/a)"
#   r = retry (resets failure counter)
#   s = skip this story, move to next
#   a = abort the loop
```

### Debugging Tips

**Enable verbose output:**

```bash
# Run bash in debug mode
bash -x ralph-loop.sh 2>&1 | tee debug.log
```

**Check iteration output:**

```bash
# Output is captured to temporary file during iteration
# Check /tmp/ for mktemp files if you need to inspect mid-iteration
ls -lt /tmp/tmp.* | head -5
```

**Validate prd.json:**

```bash
# Check JSON syntax
jq empty prd.json && echo "Valid JSON" || echo "Invalid JSON"

# Check structure
jq '.userStories[] | {id, title, passes}' prd.json

# Count completion
jq '[.userStories[] | select(.passes == true)] | length' prd.json
```

**Check agent instructions:**

```bash
# Review what the agent sees each iteration
cat CLAUDE.md
```

## Example prd.json

Here's a complete example demonstrating various features:

```json
{
  "project": "Task Manager App",
  "version": "1.0",
  "qualityChecks": ["npm run typecheck", "npm run lint", "npm test"],
  "userStories": [
    {
      "id": "US-001",
      "title": "Setup Project Structure",
      "description": "Create basic project structure with TypeScript, ESLint, and Jest configuration.",
      "priority": "high",
      "complexity": "simple",
      "passes": false,
      "acceptanceCriteria": [
        "package.json with dependencies",
        "tsconfig.json configured",
        "ESLint and Prettier configured",
        "Jest configured for TypeScript",
        "npm run typecheck passes",
        "npm run lint passes",
        "npm test runs (even if no tests yet)"
      ],
      "dependencies": [],
      "category": "setup"
    },
    {
      "id": "US-002",
      "title": "Implement Task Model",
      "description": "Create Task data model with TypeScript types and validation.",
      "priority": "high",
      "complexity": "simple",
      "passes": false,
      "acceptanceCriteria": [
        "Task interface defined with id, title, description, status, createdAt",
        "TaskStatus enum defined (todo, in_progress, done)",
        "Validation functions for task data",
        "Unit tests for validation",
        "All tests pass"
      ],
      "dependencies": ["US-001"],
      "category": "core"
    },
    {
      "id": "US-003",
      "title": "Implement Task Storage",
      "description": "Create in-memory storage for tasks with CRUD operations.",
      "priority": "high",
      "complexity": "medium",
      "passes": false,
      "acceptanceCriteria": [
        "TaskStore class with create, read, update, delete methods",
        "In-memory storage using Map",
        "Auto-generated task IDs",
        "Unit tests for all CRUD operations",
        "All tests pass"
      ],
      "dependencies": ["US-002"],
      "category": "core"
    },
    {
      "id": "US-004",
      "title": "Create CLI Interface",
      "description": "Build command-line interface for task management using commander.js.",
      "priority": "medium",
      "complexity": "medium",
      "passes": false,
      "acceptanceCriteria": [
        "CLI commands: add, list, complete, delete",
        "Help text for each command",
        "Error handling with clear messages",
        "Integration tests for CLI commands",
        "All tests pass"
      ],
      "dependencies": ["US-003"],
      "category": "interface"
    },
    {
      "id": "US-005",
      "title": "Add Task Filtering",
      "description": "Allow filtering tasks by status in list command.",
      "priority": "low",
      "complexity": "simple",
      "passes": false,
      "acceptanceCriteria": [
        "list --status=todo shows only todo tasks",
        "list --status=done shows only done tasks",
        "list with no filter shows all tasks",
        "Tests for filtering",
        "All tests pass"
      ],
      "dependencies": ["US-004"],
      "category": "feature"
    },
    {
      "id": "US-006",
      "title": "Persist Tasks to File",
      "description": "Save tasks to JSON file for persistence across sessions.",
      "priority": "medium",
      "complexity": "medium",
      "passes": false,
      "acceptanceCriteria": [
        "Tasks saved to tasks.json after each modification",
        "Tasks loaded from tasks.json on startup",
        "Graceful handling of missing or corrupted file",
        "Tests for persistence",
        "All tests pass"
      ],
      "dependencies": ["US-003"],
      "category": "feature"
    }
  ]
}
```

**Key Features Demonstrated:**

1. **Priority Levels:** high (US-001, US-002, US-003), medium (US-004, US-006), low (US-005)
2. **Dependencies:** US-002 depends on US-001, US-003 depends on US-002, etc.
3. **Complexity:** simple, medium (informs agent but doesn't block)
4. **Categories:** setup, core, interface, feature (organizational)
5. **Specific Acceptance Criteria:** Clear, testable requirements

**Expected Execution Order:**

1. US-001 (high priority, no dependencies)
2. US-002 (high priority, US-001 complete)
3. US-003 (high priority, US-002 complete)
4. US-004 (medium priority, US-003 complete) or US-006 (medium priority, US-003 complete)
5. Remaining stories by priority

**Quality Checks:**

- After each story: `npm run typecheck && npm run lint && npm test`
- Must pass before commit
- Configured for Node.js/TypeScript project

## Best Practices

### Writing Good User Stories

**Do:**

- ✓ Make acceptance criteria specific and testable
- ✓ Break large features into small, completable stories
- ✓ Set realistic priorities (not everything is high priority)
- ✓ Include dependencies to enforce order when needed
- ✓ One story = one commit (keep it atomic)

**Don't:**

- ✗ Vague acceptance criteria ("make it better")
- ✗ Stories too large to complete in one iteration
- ✗ Circular dependencies (US-001 depends on US-002 depends on US-001)
- ✗ Missing quality checks (tests, typecheck, lint)
- ✗ Assuming agent has context from previous iterations

### Optimizing for Success

**Story Size:**

- Target: Completable in one iteration (< 30 minutes of work)
- If story takes > 1 iteration repeatedly: break it down

**Quality Checks:**

- Start with basics: typecheck, lint, test
- Add more as project matures: coverage, security scans
- Keep checks fast (< 2 minutes total)

**Progress Documentation:**

- Let agent document learnings (don't micromanage)
- Review progress.txt periodically
- Consolidate when it gets large (> 1MB)

**Iteration Count:**

- Start with 10 iterations (default)
- Increase to 20-30 for large PRDs
- Use MAX_STORIES to work incrementally

**Manual Intervention:**

- Let Ralph work autonomously first
- Intervene only when stuck (same story failing 3+ times)
- Review commits after each session

## Integration with Workflow

Ralph is **Phase 6** of the complete workflow:

```
Phase 1: Discovery        →  tasks/interview-notes.md
Phase 2: PRD Generation   →  tasks/prd.md
Phase 3: Architecture     →  tasks/architecture.md
Phase 4: Edge Cases       →  tasks/edge-cases.md
Phase 5: Validation       →  Review and approve PRD
Phase 6: Build (RALPH)    →  prd.json → Working code
```

**Why Phase 6?**

- Requires clear requirements (from PRD)
- Requires architecture plan (from Phase 3)
- Requires quality checks configured (from Phase 6 setup)
- Produces working, tested, committed code

**Standalone Usage:**

- Can run Ralph without previous phases
- Just need valid prd.json
- Useful for existing projects with established requirements

### Empty Build Scenarios

Ralph gracefully handles scenarios where there's nothing to build. This is a **valid and expected situation** that can occur when:

- All user stories in prd.json already have `passes: true`
- You run Ralph after manually completing all stories
- You resume Ralph after it previously completed all work
- You're testing the workflow with a fully completed PRD

**What Happens:**

1. Ralph starts and reads prd.json
2. `get_current_story_id()` returns "NONE" (no incomplete stories)
3. Ralph displays the end-of-run summary report
4. Shows success message: "All stories complete! 🎉"
5. Offers to consolidate progress.txt if file size > 100KB
6. Exits cleanly with status 0 (success)

**Example Output:**

```
════════════════════════════════════════════════════════════
✓ BUILD SESSION COMPLETE
════════════════════════════════════════════════════════════

ℹ SESSION STATISTICS
Total session time: 0m 2s
Stories completed: 0
Stories failed/skipped: 0

════════════════════════════════════════════════════════════
Overall Progress: [███████████████████████████████████████████████] 100% (33/33)
════════════════════════════════════════════════════════════

✓ All stories complete! 🎉

Would you like to consolidate progress.txt to reduce token usage?

Run consolidation? (y/n):
```

**Why This Is Valid:**

- Allows you to verify completion status: `./ralph-loop.sh`
- Safe to run multiple times (idempotent)
- Useful after manual story completion
- Clean exit provides CI/CD integration point
- Offers maintenance (progress.txt consolidation) when appropriate

**Progress Consolidation Offer:**

When all stories are complete and progress.txt exceeds 100KB, Ralph prompts you to consolidate:

- Reduces token usage for future iterations
- Archives old entries to progress-archive.txt
- Keeps recent entries and patterns
- Optional - you can decline and consolidate later

This ensures the system remains efficient even after completing many stories.

## Future Improvements

See prd.json for planned enhancements:

- **US-022:** Handle Claude API rate limits and failures with retry logic
- **US-025:** Detect quality check failure loops and prompt for intervention
- **US-028:** Validate prd.json structure before starting loop
- **US-029:** Progress file corruption recovery

## Resources

**Related Documentation:**

- [CLAUDE.md](CLAUDE.md) - Agent instructions (what Ralph runs each iteration)
- [WORKFLOW.md](WORKFLOW.md) - Complete 6-phase workflow
- [docs/QUALITY-CHECKS.md](docs/QUALITY-CHECKS.md) - Quality check configuration
- [docs/FAQ.md](docs/FAQ.md) - Common questions and troubleshooting

**Helper Scripts:**

- `lib/capture-learning.sh` - Format progress.txt entries
- `lib/review-learnings.sh` - Review and approve learnings
- `lib/apply-learnings.sh` - Apply approved learnings to skills
- `lib/update-quality-checks.sh` - Configure checks for tech stack

**Example Projects:**

- See `tests/` directory for end-to-end test project (US-014, planned)

---

**Built with ❤️ using Claude Code and the power of autonomous iteration.**
