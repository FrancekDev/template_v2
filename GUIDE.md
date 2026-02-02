# Claude Build Workflow Guide

Complete guide to building products from idea to code using the Claude autonomous build workflow.

## Quick Start

### Prerequisites

```bash
# Required
brew install git

# Optional (needed for autonomous build phase)
brew install jq

# Optional (for quality checks on shell scripts)
brew install shellcheck
```

**About shellcheck**: Quality checks include shellcheck validation to catch common bash errors and unsafe patterns in lib/*.sh scripts. While optional, it's highly recommended to prevent bugs in automation scripts.

### Installation

```bash
# Clone or download this template
cd your-project-directory

# Run one-time setup
./one-time-setup.sh

# Start the workflow
./workflow.sh
```

### Your First Build

1. **Run workflow**: `./workflow.sh`
2. **Select tech stack**: Choose your technology (Node.js, Python, React, etc.)
3. **Answer discovery questions**: Describe your product idea through structured interview
4. **Review PRD**: Approve generated requirements and user stories
5. **Approve architecture**: Review tech stack and design decisions
6. **Validate stories**: Confirm build readiness
7. **Launch Ralph**: Autonomous build loop implements all stories

Total time: 1-3 hours from idea to working code (depending on project complexity)

---

## Workflow Overview

The Claude Build Workflow transforms ideas into working code through six structured phases:

```
Phase 0: Setup → Phase 1: Interview → Phase 2: PRD →
Phase 3: Architecture → Phase 4: Edge Cases →
Phase 5: Validate → Phase 6: Ralph Loop
```

### Phase 0: Setup
**Script**: `./one-time-setup.sh`
- Initializes git repository and directory structure
- Sets up workflow state tracking
- Validates skill files exist
- **Output**: Project ready for Phase 1

### Phase 1: Discovery Interview
**Script**: `./phases/1-discover.sh`
- Claude asks structured questions across 5 areas (Problem, Users, Features, Metrics, Scope)
- You provide detailed answers with follow-ups for clarity
- **Output**: `tasks/interview-notes.md`
- **Duration**: 15-30 minutes

### Phase 2: Generate PRD
**Script**: `./phases/2-generate-prd.sh`
- Transforms interview into structured product requirements
- Generates user stories with IDs, priorities, and acceptance criteria
- **Output**: `tasks/prd.md`
- **Duration**: 20-40 minutes

### Phase 3: Architecture Planning
**Script**: `./phases/3-architecture.sh`
- Designs tech stack, database schema, and API structure
- Makes architectural decisions based on requirements
- **Output**: `tasks/architecture.md`
- **Duration**: 30-60 minutes

### Phase 4: Edge Case Analysis
**Script**: `./phases/4-edge-cases.sh`
- Analyzes 7 categories: Input validation, concurrency, resources, failures, security, data, UX
- Adds missing scenarios to PRD
- **Output**: Updated `tasks/prd.md` + `tasks/edge-case-analysis.md`
- **Duration**: 20-40 minutes

### Phase 5: Story Validation
**Script**: `./phases/5-validate.sh`
- Validates all user stories are build-ready
- Generates final `prd.json` for autonomous building
- **Output**: `prd.json`
- **Duration**: 10-20 minutes

### Phase 6: Autonomous Build (Ralph Loop)
**Script**: `./ralph-loop.sh`
- Implements all user stories autonomously
- Runs quality checks and commits code
- **Output**: Working application
- **Duration**: 1-10+ hours (runs unattended)

**Key Difference**: Phases 0-5 are interactive and require your input. Phase 6 (Ralph) runs autonomously without human intervention.

---

## Ralph Loop: Autonomous Build System

Ralph is the autonomous build system (Phase 6) that implements user stories iteratively with quality gates and learning capture.

### What is Ralph?

Ralph (named after the autonomous build loop) is a bash script that:

1. **Reads** your product requirements from `prd.json`
2. **Selects** the highest priority incomplete user story (respecting dependencies)
3. **Implements** the story using Claude Code
4. **Validates** with quality checks (typecheck, lint, test)
5. **Commits** changes when checks pass
6. **Learns** by capturing insights to `progress.txt`
7. **Repeats** until all stories complete or max iterations reached

Each iteration has **completely fresh context** - the agent doesn't remember previous iterations. Memory comes from:

- **Git history** - committed code from previous stories
- **progress.txt** - learnings and patterns discovered
- **prd.json** - task completion status (passes: true/false)

### Monitoring Ralph Progress

Ralph provides real-time visibility into what's happening during each iteration through hierarchical stage display:

**5 Main Stages:**

1. **Prerequisites & Initialization** - Git checks, disk space validation
2. **Story Selection & Context Loading** - Parse prd.json, select next story
3. **Implementation** - Claude Code executes (with work/wait time split)
4. **Quality Validation** - Individual check status (typecheck → lint → test)
5. **Progress Update** - Verify prd.json modifications, commit changes

**Example Display:**

```
════════════════════════════════════════════════════════════
ℹ Story: US-015 - Implement user dashboard
ℹ Overall Progress: [████████░░░░] 40% (8/20 stories)
════════════════════════════════════════════════════════════

✓ Stage 1/5: Prerequisites & Initialization (0m 3s)
  ├─ Disk space check: ✓ passed (0m 0s)
  └─ Progress file check: ✓ passed (0m 0s)

✓ Stage 2/5: Story Selection & Context Loading (0m 1s)
  ├─ Selected story: ✓ passed (US-015)
  └─ Load context files: ✓ passed (0m 0s)

▶ Stage 3/5: Implementation (8m 42s)
  ├─ Work time: 7m 30s
  ├─ Wait time: 1m 12s (API retry backoff)
  └─ Running Claude Code: ⟳ running (attempt 2/4)

Stage 4/5: Quality Validation
  ├─ typecheck: ✓ passed (2m 14s)
  ├─ lint: ✓ passed (0m 45s)
  └─ test: ⟳ running... (1m 32s)
````

**Status Icons:**
- **▶** Running - Operation in progress
- **✓** Passed - Operation succeeded
- **✗** Failed - Operation failed
- **⟳** Retrying - Retry in progress
- **○** Skipped - Operation was skipped

**Split Timers:**
- **Work time** - Active implementation, checks, git operations
- **Wait time** - API retries, user prompts, rate limit cooldowns

This visibility helps you:
- Know exactly what stage Ralph is in (not just "running")
- Identify bottlenecks (which checks take longest)
- Distinguish "working" from "waiting" (API delays vs actual work)
- See immediately which quality check failed (no scrolling needed)
- Understand when it's safe to interrupt (between stories)

### How Ralph Works: The Loop Cycle

```
┌─────────────────────────────────────────────────────┐
│  1. Read prd.json + progress.txt                    │
│     (Agent gets context from git, docs, files)      │
└───────────────┬─────────────────────────────────────┘
                │
┌───────────────▼─────────────────────────────────────┐
│  2. Pick Highest Priority Story (passes: false)     │
│     (Analyzes priorities and dependencies)          │
└───────────────┬─────────────────────────────────────┘
                │
┌───────────────▼─────────────────────────────────────┐
│  3. Implement Story                                 │
│     (Writes code, tests, documentation)             │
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
Ralph kills any existing Claude processes and starts each iteration with explicit instructions:

```bash
# Kill existing processes
pkill -f "claude" 2>/dev/null || true

# Create fresh iteration prompt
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

Ralph uses the `get_current_story_id()` function to intelligently select which user story to implement next.

**Selection Criteria (in order):**
1. **Status**: Story must have `passes: false` (not yet complete)
2. **Dependencies**: All dependencies must have `passes: true`
3. **Priority**: Among eligible stories, pick highest priority

**Priority Ranking:**
- `high` = 0 (implemented first)
- `medium` = 1 (implemented second)
- `low` = 2 (implemented last)

**Example:**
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

This prevents implementing stories that depend on unfinished work and ensures code builds on stable foundations.

### Autonomous Operation & Permissions

Ralph is designed for **fully autonomous** operation using the `--dangerously-skip-permissions` CLI flag.

**Why Skip Permission Checks?**
- Each Ralph iteration spawns a fresh Claude Code process
- Manual permission prompts break the autonomous workflow
- This defeats the purpose of an unattended build loop

**Is This Safe?**

Yes, for local development with git tracking. Here's why:

**Safety Mechanisms:**
- ✅ **Git tracking** - Every change committed with full audit trail
- ✅ **Quality checks** - Code validated before commit (typecheck, lint, test)
- ✅ **Scoped operations** - All work confined to project directory
- ✅ **Easy rollback** - `git reset --hard HEAD~1` to undo any change
- ✅ **Per-story commits** - Granular control over what to keep/revert
- ✅ **Local development** - You're running your own code, not untrusted code

Every single change Ralph makes is committed to git with descriptive messages, tagged with story ID for traceability, and individually revertable.

### Multi-Story Continuation

Ralph is designed to complete multiple stories in a single run with per-story iteration limits.

**How It Works:**
- Iteration counter resets between stories (each story gets MAX_ITERATIONS attempts)
- After 2 consecutive failed iterations, prompts user: retry, skip story, or abort
- Detects when prd.json wasn't modified (no progress made) in an iteration
- Verifies story count increases after successful iteration
- Logs progress: `Iteration X/MAX - Story US-XXX - Status: [success|failed|no_progress]`

**Usage:**
```bash
# Complete all stories, max 10 iterations per story
./ralph-loop.sh 10

# Complete only 2 stories, max 5 iterations each
./ralph-loop.sh 5 2
```

### Learning Workflow

The learning system transforms session-specific discoveries into reusable knowledge through a 4-step workflow. All operations are idempotent (safe to run multiple times).

#### Step 1: Capture

**Purpose**: Record learnings after completing each user story.

**When**: Automatically after each story completion, or manually when you discover something useful.

**How**:
```bash
# Automatic: Ralph appends to progress.txt after each story
# Manual: Use helper tool or /claudeception skill
./lib/learning.sh capture
```

**Output**: Entry in `progress.txt` with this format:
```markdown
## [STORY-ID] - [Story Title]
**Date**: YYYY-MM-DD HH:MM
**Status**: ✓ Complete

### What Was Done
- Implementation details
- Files modified: src/foo.ts, tests/foo.test.ts

### Learnings for Future Iterations
- Patterns discovered (e.g., "API calls use axios with retry logic")
- Gotchas encountered (e.g., "State updates require wrapping in useCallback")
- Useful context (e.g., "Database connection pool initialized in db.ts")
```

#### Step 2: Review

**Purpose**: Filter learnings to identify which are worth applying to skills/documentation.

**When**: After completing 3-5 stories, or before applying learnings to documentation.

**How**:
```bash
./lib/learning.sh review
```

**What Happens**:
- Shows each unreviewed learning from progress.txt
- For each learning, choose:
  - **(a) Approve** - Mark for application to SKILL.md/AGENTS.md
  - **(r) Reject** - Mark as not applicable (optionally provide reason)
  - **(s) Skip** - Leave for later review
  - **(q) Quit** - Stop reviewing and save changes
- Approved learnings get `[APPROVED]` tag
- Rejected learnings get `[REJECTED: reason]` tag
- Creates automatic backup before modifications

**When to Skip**: Only skip the review step if you're confident all captured learnings are valuable and directly applicable.

#### Step 3: Apply

**Purpose**: Transfer approved learnings from progress.txt to permanent documentation (SKILL.md or AGENTS.md files).

**When**: After reviewing and approving multiple learnings.

**How**:
```bash
./lib/learning.sh apply
```

**What Happens**:
- Extracts all `[APPROVED]` learnings from progress.txt
- Interactively presents each learning
- Suggests target files based on content
- You choose: (a) apply to file, (s) skip, (q) quit
- Appends learning to chosen file
- Marks as `[APPLIED]` in progress.txt
- Logs changes to `logs/apply-learnings.log`
- Creates timestamped backup before modifications

**Idempotency**: If run multiple times, already-applied learnings are skipped. Safe to re-run.

#### Step 4: Consolidate

**Purpose**: Prevent progress.txt from growing unbounded by moving older entries to archive.

**When**: Periodically (every 10-15 stories), or when progress.txt exceeds 500 lines.

**How**:
```bash
./lib/learning.sh consolidate
```

**What Happens**:
- Reviews older completed stories
- Moves selected entries to archive file
- Keeps recent learnings accessible
- Maintains codebase patterns section at top

**Idempotency**: Safe to run multiple times. Won't duplicate archived entries.

#### When to Use Each Tool

| Scenario | Tool | Why |
|----------|------|-----|
| Just finished implementing a story | Automatic capture | Ralph adds entry to progress.txt |
| Discovered useful pattern mid-work | `/claudeception` skill | Captures on-demand without completing story |
| Want to manually add learning | `./lib/learning.sh capture` | Interactive prompt for story details |
| Completed 3-5 stories | `./lib/learning.sh review` | Batch review before applying |
| Approved learnings ready to apply | `./lib/learning.sh apply` | Transfer to SKILL.md/AGENTS.md |
| progress.txt getting large | `./lib/learning.sh consolidate` | Archive older entries |

#### Manual vs Automatic Capture

**Automatic (Recommended)**:
- Ralph captures learnings after each story completion
- Format is consistent and complete
- No extra commands needed

**Manual (`./lib/learning.sh capture`)**:
- Use when you discover something mid-session
- Use when working outside Ralph loop
- Provides interactive prompts for story details

**/claudeception Skill**:
- Triggers on-demand learning capture
- Useful during active development
- Can be called anytime, not just after story completion

---

## Advanced Topics

### Claudeception: Continuous Learning System

The Claudeception skill enables the template to learn from each project and improve over time using the 4-step learning workflow (capture → review → apply → consolidate).

**How It Works:**
1. **Capture**: During build, learnings are added to `progress.txt`
2. **Review**: Approve/reject/skip learnings with `./lib/learning.sh review`
3. **Apply**: Transfer approved learnings to SKILL.md/AGENTS.md with `./lib/learning.sh apply`
4. **Consolidate**: Archive older entries with `./lib/learning.sh consolidate`

**When to Use:**
- **On-demand capture**: `/claudeception` command during active development
- **Batch review**: After completing 3-5 user stories
- **Apply learnings**: When approved learnings are ready to transfer
- **Consolidate**: When progress.txt exceeds 500 lines

**Trigger:**
- Automatic capture: After each story completion by Ralph
- Manual capture: `/claudeception` command or `./lib/learning.sh capture`
- Manual review/apply/consolidate: Use `./lib/learning.sh` commands directly

See the "Learning Workflow" section above for detailed explanation of each step, and `skills/claudeception/SKILL.md` for complete documentation.

### Compound Engineering Workflow

The compound-engineering skill handles complex, multi-step engineering tasks efficiently.

**Capabilities:**
- Multi-agent parallel execution
- Deep planning with research
- Code review with multiple perspectives
- Design iteration and refinement
- Deployment verification

**When to Use:**
- Complex features requiring architectural decisions
- Code reviews before merging
- Performance optimization tasks
- Security audits

See `skills/compound-engineering/SKILL.md` for complete documentation.

### Agent-Browser: UI Testing and Automation

The agent-browser skill provides browser automation capabilities for web applications.

**Capabilities:**
- Automated browser interactions
- Form filling and testing
- Screenshot capture
- Web scraping
- Visual regression testing

**When to Use:**
- Testing web UI implementations
- Verifying responsive design
- Automated E2E testing
- Scraping documentation or data

See `skills/agent-browser/SKILL.md` for complete documentation.

### React Best Practices Integration

For React/Next.js projects, the template includes best practices from Vercel's guides.

**Coverage:**
- Component patterns and composition
- State management approaches
- Performance optimization
- Code splitting and lazy loading
- SEO and accessibility

See `skills/react-best-practices/SKILL.md` for complete documentation.

---

## Configuration Reference

### prd.json Structure

The `prd.json` file drives the autonomous build process. Generated by Phase 5 (Validation).

**Required Fields:**
```json
{
  "project": "Project Name",
  "version": "1.0",
  "qualityChecks": [
    "npm run typecheck",
    "npm run lint",
    "npm test"
  ],
  "userStories": [
    {
      "id": "US-001",
      "title": "Story Title",
      "description": "What the story does",
      "priority": "high|medium|low",
      "complexity": "simple|medium|complex",
      "passes": false,
      "acceptanceCriteria": [
        "Criterion 1",
        "Criterion 2"
      ],
      "dependencies": ["US-000"],
      "category": "feature|bug-fix|refactor|testing"
    }
  ]
}
```

**Validation:**
```bash
# Validate prd.json structure and dependencies
./lib/validate-prd.sh
```

### progress.txt Format

Captures learnings from each iteration for future reference and skill improvement.

**Structure:**
```markdown
# Project Progress

**Started:** YYYY-MM-DD

## Codebase Patterns

[General reusable patterns discovered across the project]

## Iteration History

### [STORY-ID] - [Title]
**Date**: YYYY-MM-DD HH:MM
**Status**: ✓ Complete

#### What Was Done
- Implementation details

#### Learnings for Future Iterations
- Patterns and insights
```

**Management:**
```bash
# Capture new learning
./lib/learning.sh capture

# Consolidate when file grows large (>1MB)
./lib/learning.sh consolidate
```

### Quality Checks Configuration

Quality checks are automatically configured based on your selected tech stack.

**Tech Stack → Quality Checks:**
- **Node.js/TypeScript**: `npm run typecheck`, `npm run lint`, `npm test`
- **Python**: `mypy .`, `pylint src/`, `pytest`
- **React/Next.js**: `npm run typecheck`, `npm run lint`, `npm test`, `npm run build`
- **Go**: `go vet ./...`, `go test ./...`
- **Documentation**: Markdown linting and link validation
- **Research/Data**: Jupyter notebook validation

**Manual Update:**
```bash
# Reconfigure quality checks for current tech stack
./lib/update-quality-checks.sh
```

### CLAUDE.md Agent Instructions

The `CLAUDE.md` file contains instructions for the autonomous agent during Phase 6 (Ralph loop).

**Key Sections:**
- Workflow summary (read context → implement → validate → commit)
- Quality requirements (all checks must pass)
- Documentation requirements (update progress.txt and AGENTS.md)
- Commit message format
- Completion signal (`<promise>COMPLETE</promise>`)

**Don't modify** unless you understand the autonomous workflow deeply.

---

## Troubleshooting

### Issue 1: Max Iterations Reached Without Completion

**Symptoms:**
- Ralph exits after N iterations without completing the story
- Message: "Max iterations (N) reached"

**Causes:**
- Story too complex for single implementation attempt
- Quality checks consistently failing
- Agent stuck in retry loop

**Solutions:**
1. **Increase max iterations**: `./ralph-loop.sh 20` (default: 10)
2. **Split the story**: Break into smaller, focused stories
3. **Review quality checks**: Ensure they're appropriate for current code
4. **Check progress.txt**: Look for repeated errors or patterns
5. **Manual intervention**: Implement story manually, commit, mark `passes: true`

### Issue 2: Quality Checks Failing Repeatedly

**Symptoms:**
- Agent fixes issues but checks still fail
- Same errors appear across iterations
- Build never gets committed

**Causes:**
- Incorrect quality check configuration
- Missing dependencies or tools
- Incompatible code changes

**Solutions:**
1. **Run checks manually**: `npm run typecheck`, `npm run lint`, `npm test`
2. **Check dependencies**: `npm install` or equivalent for your stack
3. **Review check config**: Verify `prd.json` quality checks match project setup
4. **Temporarily skip**: Edit `prd.json` to remove failing check (fix later)
5. **Reset and retry**: `git reset --hard HEAD`, restart Ralph loop

### Issue 3: Stories Not Completing Despite Passing Checks

**Symptoms:**
- Code works, checks pass, but story remains `passes: false`
- No commit created
- Ralph skips to next iteration without marking complete

**Causes:**
- Agent didn't update `prd.json` to set `passes: true`
- prd.json got corrupted or is invalid JSON
- Agent thought story incomplete due to misunderstanding

**Solutions:**
1. **Manual mark complete**: Edit `prd.json`, set `"passes": true` for the story
2. **Validate prd.json**: `./lib/validate-prd.sh`
3. **Check git commits**: `git log --oneline` - verify code was committed
4. **Review agent output**: Look for completion signal or errors in logs

### Issue 4: progress.txt Growing Too Large

**Symptoms:**
- progress.txt exceeds 1MB
- Token usage warning during builds
- Slow iteration startup

**Causes:**
- Many iterations with detailed learnings
- No consolidation performed

**Solutions:**
1. **Consolidate progress**: `./lib/learning.sh consolidate`
2. **Archive old entries**: Move completed project entries to `progress-archive.txt`
3. **Review and approve**: `./lib/learning.sh review` to filter useful insights
4. **Apply to skills**: `./lib/learning.sh apply` to move patterns to SKILL.md files

### Issue 5: Circular Dependencies or Stories Can't Start

**Symptoms:**
- Ralph skips stories saying "dependencies not met"
- No eligible stories to work on
- Build stalls with incomplete stories remaining

**Causes:**
- Circular dependency in user stories (A depends on B, B depends on A)
- Story depends on itself
- Invalid dependency IDs

**Solutions:**
1. **Validate dependencies**: `./lib/validate-prd.sh` (detects circular deps)
2. **Review dependency chain**: Check `prd.json` user story `dependencies` arrays
3. **Fix circular deps**: Remove or reorder dependencies to break cycle
4. **Verify IDs**: Ensure all dependency IDs reference existing stories

### Issue 6: Permission Prompts Breaking Autonomous Operation

**Symptoms:**
- Ralph loop pauses waiting for permission approval
- Build requires manual intervention
- "Waiting for permission" messages in output

**Causes:**
- Not using `--dangerously-skip-permissions` flag
- Manual command execution outside Ralph

**Solutions:**
1. **Use Ralph script**: Always run `./ralph-loop.sh`, not manual `claude` commands
2. **Check ralph-loop.sh**: Verify it includes `--dangerously-skip-permissions` flag
3. **Understand risks**: This flag is safe for local git-tracked development

### Issue 7: Disk Space Warnings or Build Failures

**Symptoms:**
- "Low disk space" warnings
- Build fails with write errors
- progress.txt or git operations fail

**Causes:**
- Less than 100MB free disk space
- Large log files or build artifacts

**Solutions:**
1. **Check disk space**: `df -h .`
2. **Clean build artifacts**: `rm -rf node_modules/.cache`, `npm run clean`
3. **Archive old content**: Move completed projects to external storage
4. **Consolidate progress**: `./lib/learning.sh consolidate`

### Issue 8: Ralph Selects Wrong Story or Skips Dependencies

**Symptoms:**
- High priority stories skipped
- Stories implemented in wrong order
- Dependencies not respected

**Causes:**
- Incorrect priority values in prd.json
- Malformed dependencies array
- Bug in get_current_story_id() function

**Solutions:**
1. **Validate prd.json**: `./lib/validate-prd.sh`
2. **Check priorities**: Ensure `"priority": "high|medium|low"` (not numeric)
3. **Check dependencies**: Ensure `"dependencies": ["US-001"]` (array of strings)
4. **Manual selection**: Edit prd.json to mark blockers complete first

---

## Best Practices

### Writing Good User Stories

**DO:**
- ✅ Keep stories small (1-3 files modified)
- ✅ Include clear acceptance criteria (3-5 specific points)
- ✅ Specify priority explicitly (high/medium/low)
- ✅ List dependencies on other stories
- ✅ Add technical notes (library versions, API endpoints)
- ✅ Use consistent ID format (US-001, US-002, etc.)

**DON'T:**
- ❌ Create epic-sized stories (split into multiple)
- ❌ Use vague criteria ("works well", "is fast")
- ❌ Assume agent knows your existing code patterns
- ❌ Skip dependencies (leads to broken builds)
- ❌ Mix multiple unrelated features in one story

**Example Good Story:**
```json
{
  "id": "US-042",
  "title": "Add Email Validation to Signup Form",
  "description": "Validate email format on client and server to prevent invalid signups",
  "priority": "high",
  "complexity": "simple",
  "acceptanceCriteria": [
    "Client-side validation shows error for invalid email format",
    "Server-side validation rejects invalid emails with 400 status",
    "Uses RFC 5322 compliant regex pattern",
    "Error message: 'Please enter a valid email address'",
    "Test coverage for valid/invalid email cases"
  ],
  "dependencies": ["US-040"],
  "category": "feature"
}
```

### Optimizing for Success

**Before Starting Build:**
1. **Tech stack selected**: Run `./workflow.sh` and choose appropriate stack
2. **Quality checks tested**: Manually verify checks pass on empty project
3. **Dependencies installed**: All tools available (npm, pytest, etc.)
4. **Git initialized**: Clean git status before starting
5. **Disk space checked**: At least 500MB free

**During Build:**
1. **Monitor first 2-3 stories**: Ensure pattern is working
2. **Check commits**: `git log --oneline` to verify progress
3. **Review progress.txt**: Look for useful learnings vs noise
4. **Watch for patterns**: Repeated failures indicate configuration issue

**After Build:**
1. **Review all commits**: `git log --stat` to see what changed
2. **Run tests manually**: Verify quality checks actually work
3. **Consolidate learnings**: `./lib/learning.sh consolidate`
4. **Apply to skills**: `./lib/learning.sh apply` for reusable patterns

### Documentation Structure

Understanding where to document learnings prevents duplication and ensures knowledge is discoverable.

#### Three Documentation Layers

| File Type | Scope | Lifetime | When to Use | Examples |
|-----------|-------|----------|-------------|----------|
| **progress.txt** | Session learnings | Ephemeral (current project) | After each story completion | "API uses axios with retry", "useState requires useCallback" |
| **AGENTS.md** | Directory patterns | Project-specific | When implementing directory-specific patterns | "controllers/ uses RESTful routes", "models/ uses ActiveRecord" |
| **SKILL.md** | Universal patterns | Permanent (cross-project) | When discovering reusable techniques | "flock for concurrency", "jq for JSON parsing" |

#### Decision Flowchart

```
Is this learning specific to this story/session?
├─ YES → progress.txt
│
└─ NO → Is it specific to one directory/component?
    ├─ YES → AGENTS.md (in that directory)
    │
    └─ NO → Is it a general technique/pattern?
        └─ YES → SKILL.md (via learning.sh apply)
```

#### What Belongs in Each File

**progress.txt** (Session Learnings):
- Story-specific implementation details
- Gotchas encountered during this build
- File modifications made
- Temporary context for next iteration
- **Examples**:
  - "UserController needs @user = current_user check"
  - "npm install failed until Node upgraded to v18"
  - "Database migration added user_role column"

**AGENTS.md** (Directory Patterns):
- Architecture decisions for this directory
- Key dependencies and why they're used
- Testing patterns specific to this component
- Common pitfalls in this area of the codebase
- **Examples**:
  - "controllers/ uses before_action for authentication"
  - "services/ directory contains business logic extracted from models"
  - "All API responses use Jbuilder templates in views/"

**SKILL.md** (Universal Patterns):
- Techniques that work across any project
- Tool usage patterns (bash, git, testing frameworks)
- General programming principles
- Debugging approaches
- **Examples**:
  - "Use flock with file descriptor 200 for bash concurrency"
  - "grep -c needs || echo 0 with set -euo pipefail"
  - "Test idempotency by running operations twice"

#### Anti-Patterns (Don't Do This)

❌ **DON'T** put story-specific details in SKILL.md
```
Bad: "UserController line 42 needs authentication check"
Good (progress.txt): "UserController needs @user = current_user check"
```

❌ **DON'T** put universal patterns in progress.txt only
```
Bad: Learning about flock stays in progress.txt and gets lost
Good: Apply to SKILL.md via ./lib/learning.sh apply
```

❌ **DON'T** duplicate patterns across multiple files
```
Bad: Same git workflow in both progress.txt and SKILL.md
Good: progress.txt → review → apply to SKILL.md → consolidate progress.txt
```

#### Workflow Integration

1. **Capture** to progress.txt (automatic after each story)
2. **Review** learnings (`./lib/learning.sh review`) to approve/reject
3. **Apply** approved learnings to AGENTS.md or SKILL.md (`./lib/learning.sh apply`)
4. **Consolidate** progress.txt to prevent unbounded growth (`./lib/learning.sh consolidate`)

See "Learning Workflow" section above for detailed explanation of each step.

### When to Intervene Manually

Ralph is autonomous, but sometimes manual intervention is better:

**Intervene When:**
- Story attempts exceed 5 without progress
- Same error repeats 3+ times
- Quality check configuration is wrong (fix config, restart)
- Story is fundamentally blocked (missing external resource)
- Agent is clearly stuck in retry loop

**How to Intervene:**
1. **Stop Ralph**: Ctrl+C to exit loop
2. **Fix issue manually**: Implement story or fix configuration
3. **Commit changes**: `git add . && git commit -m "fix: manual intervention for US-XXX"`
4. **Mark complete**: Edit `prd.json`, set `"passes": true`
5. **Resume Ralph**: `./ralph-loop.sh 10` to continue

**Don't Intervene When:**
- First or second attempt at story (give it time)
- Agent is making progress (different errors each iteration)
- Quality checks are legitimately catching issues (let agent fix)

---

## Related Files and Resources

### Core Documentation
- **CLAUDE.md** - Agent instructions for autonomous build phase
- **README.md** - Project overview and quick start
- **prd.json** - Generated requirements file (drives Ralph loop)
- **progress.txt** - Learnings captured across iterations
- **patterns.md** - Reusable patterns extracted from building this template

### Discovered Patterns

The **patterns.md** file contains reusable insights extracted from the complete build history of this template. It serves as a reference for implementation patterns discovered during development.

**What it contains:**
- Skill integration patterns
- Learning management workflow patterns
- Backup and recovery patterns
- Quality check patterns by tech stack
- Ralph loop story selection patterns
- Error handling patterns

These are reference examples from building the template itself. You can use them as inspiration when implementing similar functionality in your own projects.

### Helper Scripts
- **lib/learning.sh** - Learning management tool (capture, review, apply, consolidate)
- **lib/validate-prd.sh** - Validate prd.json structure and dependencies
- **lib/update-quality-checks.sh** - Reconfigure quality checks for tech stack
- **lib/check.sh** - System checks (dependencies, disk space, progress file size)
- **lib/archive-prd.sh** - Archive completed projects and start fresh

## Archiving Completed Projects

When you finish a project and want to start a new one:

### Archive the Current Project

```bash
./lib/archive-prd.sh --project-name "My Project Name"
```

This:
- Moves prd.json to `archive/build-YYYY-MM-DD/`
- Archives progress.txt and tasks/ directory
- Creates fresh prd.json template
- Logs the archive

### Archive Structure

```
archive/
  build-2026-01-30/     # Completed project
    prd.json            # Task definitions
    progress.txt        # Build history
    tasks/              # Phase outputs
  archive-log.txt       # History of archives
```

### Starting a New Project

After archiving:
1. Edit fresh `prd.json` or run `./workflow.sh` to generate new PRD
2. Run `./ralph-loop.sh` to build autonomously
3. Old project preserved in archive/

### Restoring from Archive

Reference old project:
```bash
cat archive/build-2026-01/prd.json
```

Continue old project:
```bash
cp archive/build-2026-01/prd.json ./prd.json
./ralph-loop.sh
```

---

### Skills Documentation
- **skills/claudeception/SKILL.md** - Continuous learning system
- **skills/compound-engineering/SKILL.md** - Complex engineering workflows
- **skills/agent-browser/SKILL.md** - Browser automation and testing
- **skills/react-best-practices/SKILL.md** - React/Next.js patterns

### Additional Guides
- **docs/NON-CODE-PROJECTS.md** - Using template for documentation and research
- **docs/FAQ.md** - Frequently asked questions
- **docs/OFFLINE-WORK.md** - Working offline with cached resources
- **docs/GIT-WORKFLOW.md** - Git best practices with this template

---

## Summary

The Claude Build Workflow provides a systematic path from idea to working code:

1. **Phases 0-5**: Interactive planning and validation (1-3 hours)
2. **Phase 6 (Ralph)**: Autonomous implementation (runs unattended)

**Key Benefits:**
- Structured discovery ensures complete requirements
- Quality gates prevent technical debt
- Autonomous building frees you from implementation details
- Learning capture improves template over time
- Works for code and non-code projects

**Getting Started:**
```bash
./one-time-setup.sh
./workflow.sh
```

For questions, issues, or contributions, see the main README.md.
