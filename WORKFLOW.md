# Claude Build Workflow Guide

Complete guide to building products from idea to code using the Claude autonomous build workflow.

## Table of Contents

1. [Overview](#overview)
2. [Quick Start](#quick-start)
3. [Phase-by-Phase Guide](#phase-by-phase-guide)
4. [File Structure](#file-structure)
5. [Best Practices](#best-practices)
6. [Troubleshooting](#troubleshooting)
7. [Advanced Usage](#advanced-usage)

## Overview

The Claude Build Workflow is a systematic approach to product development that transforms ideas into working code through six structured phases:

```
Idea → Interview → PRD → Architecture → Edge Cases → Validation → Build
```

### Workflow Principles

1. **Systematic Discovery**: Structured interviews capture complete requirements
2. **Comprehensive Planning**: PRD documents all features with clear acceptance criteria
3. **Architecture First**: Tech stack and design decisions made upfront
4. **Quality Gates**: Edge case analysis and validation ensure build-ready stories
5. **Autonomous Building**: Ralph loop implements stories iteratively with quality checks

### Who Is This For?

- Solo developers building MVPs
- Teams wanting structured product development
- Anyone who wants to move from idea to code systematically
- Projects that benefit from autonomous, iterative building

**Works for both code and non-code projects:**
- Software development (web apps, APIs, CLIs)
- Documentation (user guides, API docs, wikis)
- Research (data analysis, academic research)
- Content creation (tutorials, ebooks, courses)

See [docs/NON-CODE-PROJECTS.md](docs/NON-CODE-PROJECTS.md) for detailed guidance on documentation and research projects.

## Quick Start

### Prerequisites

```bash
# Required
brew install git

# Optional (needed for Phase 6)
brew install jq
```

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
2. **Answer discovery questions**: Describe your product idea
3. **Review and approve PRD**: Check generated requirements
4. **Approve architecture**: Review tech stack choices
5. **Review edge cases**: Ensure all scenarios covered
6. **Validate stories**: Confirm build readiness
7. **Launch build**: Ralph loop autonomously implements

## Phase-by-Phase Guide

### Phase 0: Setup

**Purpose**: Initialize project structure

**Script**: `./one-time-setup.sh`

**What It Does**:
- Initializes git repository
- Creates directory structure
- Sets up workflow state tracking
- Validates skill files exist
- Creates initial progress.txt

**Output**: Project ready for Phase 1

---

### Phase 1: Discovery Interview

**Purpose**: Understand what you want to build

**Script**: `./phases/1-discover.sh`

**Process**:
1. Claude asks structured questions across 5 areas:
   - Problem & Solution
   - Target Users
   - Core Features
   - Success Metrics
   - Scope & Boundaries

2. You answer each question, with follow-ups for clarity

3. Claude generates formatted interview notes

**Duration**: 15-30 minutes

**Output**: `tasks/interview-notes.md`

**Tips**:
- Be specific about features (not vague)
- Identify what's explicitly OUT of scope
- Think about your MVP, not the full vision
- Mention any existing systems to integrate with

**Example Questions**:
```
Q: What problem are you trying to solve?
A: Developers waste time context-switching between documentation sites.
   I want a unified search across all their project's documentation.

Q: Who are the primary users?
A: Professional developers working on projects with 5+ dependencies.
   They're technical, familiar with CLI tools, value speed.

Q: What are the essential features?
A:
   - Search across multiple doc sources simultaneously
   - Save favorite doc sources per project
   - CLI interface for quick access
   - Cache results for offline use
```

---

### Phase 2: Generate PRD

**Purpose**: Transform interview into structured requirements

**Script**: `./phases/2-generate-prd.sh`

**Process**:
1. Claude reads interview notes
2. Asks 3-5 clarifying questions
3. Generates comprehensive PRD with:
   - Product overview
   - User stories (with IDs, priorities, acceptance criteria)
   - Technical requirements
   - Success metrics

**Duration**: 20-40 minutes

**Output**: `tasks/prd.md`

**What Makes a Good User Story**:
```markdown
### US-001: User Authentication
**Priority:** High
**Estimated Complexity:** Medium

**User Story:**
As a new user, I want to create an account with email and password,
so that I can securely access the application.

**Acceptance Criteria:**
- [ ] Form accepts email (validates format) and password (min 8 chars)
- [ ] Shows inline validation errors
- [ ] Hashes password with bcrypt before storing
- [ ] Creates user record in database
- [ ] Returns JWT token on successful registration
- [ ] Shows error if email already exists

**Technical Notes:**
- Use Prisma user model
- JWT expires in 15 minutes
- Implement rate limiting (5 attempts per 15 min)

**Dependencies:**
- None (foundation story)
```

**Red Flags to Watch For**:
- ❌ Stories too large ("Build entire auth system")
- ❌ Vague criteria ("Form works correctly")
- ❌ Missing error scenarios
- ❌ No priorities assigned

---

### Phase 3: Architecture Planning

**Purpose**: Design technical foundation

**Script**: `./phases/3-architecture.sh`

**Process**:
1. Claude analyzes PRD requirements
2. Proposes complete architecture:
   - Frontend framework
   - Backend framework
   - Database choice
   - Key libraries
   - API design
   - Directory structure
   - Security approach
   - Testing strategy

3. You provide feedback on tech choices

**Duration**: 30-45 minutes

**Output**: `tasks/architecture.md`

**Key Decisions**:

**Frontend**:
- React/Next.js: SEO, SSR, large ecosystem
- Vue/Nuxt: Simpler learning curve
- Svelte/SvelteKit: Performance-first

**Backend**:
- Express/Fastify: Separate API server
- Next.js API routes: Fullstack framework
- tRPC: End-to-end type safety

**Database**:
- PostgreSQL: Relational data, complex queries
- MongoDB: Flexible schema, documents
- SQLite: Simplicity, no separate server

**Example Architecture Section**:
```markdown
## Tech Stack

### Frontend
**Framework:** Next.js 14 (App Router)
**Reasoning:**
- SEO important for landing pages
- API routes eliminate need for separate backend
- React Server Components reduce client bundle

**Key Libraries:**
- State: React Query (server state) + Zustand (client state)
- Styling: Tailwind CSS
- Forms: React Hook Form + Zod validation
- Auth: NextAuth.js

### Database
**Type:** PostgreSQL via Prisma
**Reasoning:**
- Relational data (users, posts, comments)
- ACID compliance needed
- Prisma provides type-safe queries

**Hosting:** Supabase (managed Postgres + auth + storage)
```

---

### Phase 4: Edge Case Analysis

**Purpose**: Identify missing scenarios and error handling

**Script**: `./phases/4-edge-cases.sh`

**Process**:
1. Claude analyzes each story across 7 categories:
   - Authentication & Authorization
   - Data Validation & Input
   - Network & API Errors
   - State & Race Conditions
   - Empty States & No Data
   - Boundary Conditions & Limits
   - Third-Party Dependencies

2. Updates PRD with additional acceptance criteria or new stories

3. Generates summary report

**Duration**: 30-60 minutes (depending on story count)

**Output**: Updated `tasks/prd.md` with edge cases

**Before Edge Case Analysis**:
```markdown
### US-003: Display User Dashboard

**Acceptance Criteria:**
- [ ] Shows user's recent posts
- [ ] Displays profile information
```

**After Edge Case Analysis**:
```markdown
### US-003: Display User Dashboard

**Acceptance Criteria:**
- [ ] Shows user's recent posts (up to 10)
- [ ] Displays profile information
- [ ] **[EMPTY]** Shows "No posts yet" message if user has 0 posts
- [ ] **[AUTH]** Redirects to login if not authenticated
- [ ] **[NETWORK]** Shows loading skeleton while fetching data
- [ ] **[NETWORK]** Shows error message if API fails
- [ ] **[NETWORK]** Retries failed requests up to 3 times
- [ ] **[BOUNDARY]** Paginates if user has >10 posts
```

**Value of Edge Case Analysis**:
- Prevents "forgot to handle X" bugs
- Ensures good UX in error scenarios
- Documents expected behavior upfront
- Reduces back-and-forth during building

---

### Phase 5: Story Quality Validation

**Purpose**: Ensure stories are ready for autonomous building

**Script**: `./phases/5-validate.sh`

**Process**:
1. Claude validates each story against 7 quality criteria
2. Identifies issues by severity:
   - BLOCKING: Must fix before build
   - HIGH: Should fix for quality
   - MEDIUM: Nice to improve
   - LOW: Polish

3. Generates detailed report with specific fix recommendations

**Duration**: 20-30 minutes

**Output**: `tasks/story-quality-report.md`

**Quality Criteria**:

1. **Clear & Concise**: 1-7 word title, single objective
2. **Single Session Scope**: Completable in 1-4 hours
3. **Testable Criteria**: 3-5 specific, measurable criteria
4. **Clear Dependencies**: No circular dependencies
5. **Appropriate Priority**: Aligned with dependencies
6. **Complexity Estimate**: Simple/Medium/Complex
7. **Technical Feasibility**: Implementable with chosen stack

**Example Validation Report**:
```markdown
### US-005: User Profile Page

**Assessment:** ⚠️ Needs Minor Fixes

**Issues Found:**
1. ❌ **Single Session Scope:** Too large
   - Combines profile display + editing + image upload
   - Recommend splitting into US-005a, US-005b, US-005c

2. ⚠️ **Testable Criteria:** Missing validation details
   - "Form validates input" is vague
   - Should specify: name length, email format, etc.

**Recommendations:**
1. Split into: Display Profile, Edit Profile, Upload Avatar
2. Add specific validation criteria
3. Add error handling criteria
```

**When to Proceed**:
- ✅ Zero BLOCKING issues
- ✅ All stories have ≥3 acceptance criteria
- ✅ No circular dependencies
- ✅ Stories are appropriately sized

---

### Phase 6: Build

**Purpose**: Convert PRD to JSON and launch autonomous build

**Script**: `./phases/6-build.sh`

**Process**:
1. Convert `tasks/prd.md` to `prd.json` format
2. Validate JSON structure
3. Show build summary (story count, priorities)
4. Launch Ralph autonomous build loop

**Duration**: Automated (build loop runs autonomously)

**Output**: `prd.json` + working application

**📖 For complete Ralph loop documentation, see [RALPH.md](RALPH.md)**
Covers: architecture, failure handling, troubleshooting, examples

**prd.json Format**:
```json
{
  "project": "My Awesome App",
  "qualityChecks": [
    "npm run typecheck",
    "npm run lint",
    "npm test"
  ],
  "userStories": [
    {
      "id": "US-001",
      "title": "User Registration",
      "description": "As a new user, I want to create an account...",
      "priority": "high",
      "passes": false,
      "acceptanceCriteria": [
        "Form accepts email and password",
        "Validates email format",
        "Hashes password before storing"
      ]
    }
  ]
}
```

**Ralph Loop Process**:
```
Loop:
  1. Read prd.json and progress.txt
  2. Pick highest priority story with passes: false
  3. Implement the story (following CLAUDE.md instructions)
  4. Run quality checks (typecheck, lint, test)
  5. If checks fail → fix and retry
  6. If checks pass → update docs and commit
  7. Mark story as passes: true in prd.json
  8. If all stories pass → COMPLETE
```

**Learning Capture (Step 6 Detail)**:

After each story completion, learnings are automatically captured to `progress.txt`:

```markdown
## [US-001] - Story Title
**Date**: 2026-01-21 14:30
**Status**: ✓ Complete

### What Was Done
- Bullet points of implementation details
- Files modified: src/foo.ts, tests/foo.test.ts

### Learnings for Future Iterations
- Patterns discovered (e.g., "API calls use axios with retry logic")
- Gotchas encountered (e.g., "State updates require wrapping in useCallback")
- Useful context (e.g., "Database connection pool is initialized in db.ts")
```

**What Gets Captured:**
- **Story ID and Title**: Which user story was completed
- **Date/Time**: When the work was done
- **Implementation Details**: Files changed, features added, tests written
- **Patterns Discovered**: Reusable code patterns, architectural decisions
- **Gotchas Encountered**: Edge cases, common mistakes, platform quirks
- **Useful Context**: Information that helps future iterations

**Capture Methods:**
1. **Automatic** - Agent follows CLAUDE.md instructions after each story
2. **Manual Helper** - Run `./lib/capture-learning.sh` for guided entry
3. **On-Demand** - Use `/claudeception` skill to extract learnings from session

**Why This Matters:**
- Each iteration learns from previous iterations via `progress.txt`
- Prevents repeating mistakes or rediscovering solutions
- Builds compound knowledge over time
- Creates a record of architectural decisions and rationale

**Monitoring Build Progress**:
```bash
# Watch git commits
git log --oneline

# Check prd.json for completed stories
cat prd.json | jq '.userStories[] | select(.passes == true)'

# Read progress.txt for learnings
cat progress.txt
```

## File Structure

```
your-project/
├── skills/                    # Claude skill prompts
│   ├── interview/
│   │   └── SKILL.md          # Discovery interview questions
│   ├── prd/
│   │   └── SKILL.md          # PRD generation instructions
│   ├── architecture/
│   │   └── SKILL.md          # Architecture planning guide
│   ├── edge-cases/
│   │   └── SKILL.md          # Edge case analysis framework
│   ├── story-quality/
│   │   └── SKILL.md          # Story validation criteria
│   ├── claudeception/
│   │   └── SKILL.md          # Continuous learning system
│   ├── agent-browser/
│   │   └── SKILL.md          # Browser automation capabilities
│   ├── compound-engineering/
│   │   └── SKILL.md          # Compound engineering methodology
│   └── react-best-practices/
│       └── SKILL.md          # React and Next.js optimization patterns
│
├── phases/                    # Phase scripts
│   ├── 1-discover.sh         # Discovery interview
│   ├── 2-generate-prd.sh     # PRD generation
│   ├── 3-architecture.sh     # Architecture planning
│   ├── 4-edge-cases.sh       # Edge case analysis
│   ├── 5-validate.sh         # Story validation
│   └── 6-build.sh            # Build launcher
│
├── tasks/                     # Workflow outputs
│   ├── interview-notes.md    # Phase 1 output
│   ├── prd.md                # Phase 2 output (updated in Phase 4)
│   ├── architecture.md       # Phase 3 output
│   ├── prd-before-edge-cases.md  # Backup before Phase 4
│   └── story-quality-report.md   # Phase 5 output
│
├── lib/                       # Helper scripts
│   ├── capture-learning.sh   # Learning capture helper
│   ├── review-learnings.sh   # Review and approve learnings
│   ├── apply-learnings.sh    # Apply approved learnings to skills
│   └── update-quality-checks.sh  # Configure quality checks per tech stack
│
├── docs/                      # Specialized guides
│   ├── FAQ.md                # Common questions and troubleshooting
│   └── QUALITY-CHECKS.md     # Quality check configuration guide
│
├── examples/                  # Example prd.json files
│   ├── README.md             # Guide to examples and best practices
│   └── prd-task-manager.json # Example: Task Manager CLI app
│
├── workflow.sh               # Main orchestrator
├── one-time-setup.sh         # Initial setup
├── ralph-loop.sh             # Autonomous build loop
│
├── CLAUDE.md                 # Agent instructions for building
├── WORKFLOW.md               # This file
├── RALPH.md                  # Ralph autonomous build loop documentation
├── CONTRIBUTING.md           # Guide to extending and customizing
├── README.md                 # Project overview
├── AGENTS.md                 # Agent memory (created during build)
│
├── prd.json                  # Phase 6 output (input to Ralph loop)
├── progress.txt              # Build iteration history
└── .workflow-state           # Current workflow phase (don't edit)
```

## Best Practices

### Discovery Phase

**Do:**
- Be specific about features and requirements
- Identify what's explicitly out of scope
- Think about your MVP, not your dream product
- Mention integrations with existing systems
- Describe your target users concretely

**Don't:**
- Rush through questions
- Be vague ("make it good")
- Skip the "out of scope" section
- Assume Claude knows your domain

### PRD Phase

**Do:**
- Ask clarifying questions if anything is unclear
- Request story splits if they seem too large
- Ensure every story has clear acceptance criteria
- Review priorities carefully

**Don't:**
- Accept vague acceptance criteria
- Let stories combine multiple features
- Skip documenting dependencies
- Forget about error scenarios

### Architecture Phase

**Do:**
- Share your tech preferences upfront
- Ask about trade-offs
- Consider your team's skills
- Think about hosting costs
- Plan for testability

**Don't:**
- Over-engineer for scale you don't need
- Choose unfamiliar tech without good reason
- Skip security considerations
- Forget about deployment

### Edge Case Phase

**Do:**
- Review every new acceptance criterion
- Think about your specific domain edge cases
- Prioritize critical security scenarios
- Consider the user experience in errors

**Don't:**
- Skip this phase (it's crucial)
- Accept every edge case as critical
- Add edge cases that will never happen
- Forget about empty states

### Validation Phase

**Do:**
- Fix all BLOCKING issues before building
- Consider splitting large stories
- Ensure dependencies are clear
- Verify tech stack supports all stories

**Don't:**
- Ignore BLOCKING issues
- Rush through validation
- Skip re-validation after fixes
- Proceed with circular dependencies

### Build Phase

**Do:**
- Let Ralph loop run autonomously
- Review progress.txt after each iteration
- Check commits to understand changes
- Run the app periodically to see progress

**Don't:**
- Interrupt the loop mid-iteration
- Skip quality checks to "move faster"
- Ignore failing tests
- Modify files while Ralph is running

## Troubleshooting

### Workflow Issues

**Problem**: Phase script shows "skill file not found"
```bash
# Solution: Run setup
./one-time-setup.sh
```

**Problem**: Can't resume workflow
```bash
# Check current phase
cat .workflow-state

# Manually set phase (0-6)
echo "3" > .workflow-state

# Reset workflow
rm .workflow-state
./workflow.sh
```

**Problem**: Missing expected output file
```bash
# Example: Phase 2 complete but no prd.md
# Solution: Re-run the phase
./phases/2-generate-prd.sh
```

### PRD Quality Issues

**Problem**: Stories are too large
```bash
# Solution: Split them manually in tasks/prd.md
# Or ask Claude to split specific stories in Phase 2
```

**Problem**: Missing acceptance criteria
```bash
# Solution: Add them manually or re-run edge case analysis
./phases/4-edge-cases.sh
```

**Problem**: Circular dependencies
```bash
# Solution: Identify and break the cycle
# US-A depends on US-B, US-B depends on US-A
# One must be made independent or create US-Foundation they both depend on
```

### Build Phase Issues

**Problem**: prd.json validation fails
```bash
# Check JSON syntax
jq . prd.json

# Common issues:
# - Missing commas
# - Trailing commas
# - Unescaped quotes in strings
```

**Problem**: Ralph loop gets stuck on one story
```bash
# Check what's failing
git log
cat progress.txt

# Common causes:
# - Quality checks failing
# - Acceptance criteria unclear
# - Missing dependencies (npm packages, etc.)
```

**Problem**: Tests failing repeatedly
```bash
# Manually investigate
npm test

# Fix issues and update progress.txt with learnings
# Ralph will use this context in next iteration
```

## Advanced Usage

### Running Phases Individually

```bash
# Skip orchestrator, run phases directly
./phases/1-discover.sh
./phases/2-generate-prd.sh
# ... etc
```

### Jumping to Specific Phase

```bash
# Via workflow.sh
./workflow.sh
# Choose option 2 (Skip to specific phase)

# Or manually
echo "4" > .workflow-state
./workflow.sh
```

### Re-running Phases

Phases can be re-run to refine outputs:

```bash
# Re-run PRD generation with more context
./phases/2-generate-prd.sh

# Re-validate after fixing issues
./phases/5-validate.sh
```

### Customizing Skills

Skill files in `skills/*/SKILL.md` can be edited to customize:
- Interview questions
- PRD structure
- Architecture frameworks
- Edge case categories
- Validation criteria

### Using Without workflow.sh

```bash
# Manual workflow
./one-time-setup.sh
./phases/1-discover.sh
# (save output to tasks/interview-notes.md)
./phases/2-generate-prd.sh
# (save output to tasks/prd.md)
./phases/3-architecture.sh
# (save output to tasks/architecture.md)
./phases/4-edge-cases.sh
# (update tasks/prd.md)
./phases/5-validate.sh
# (save report to tasks/story-quality-report.md)
./phases/6-build.sh
# (convert to prd.json and start Ralph)
```

### Custom Quality Checks

Edit `prd.json` to customize quality checks:

```json
{
  "qualityChecks": [
    "npm run typecheck",
    "npm run lint",
    "npm run test",
    "npm run e2e",          // Add E2E tests
    "npm run security-scan" // Add security scanning
  ]
}
```

### Integrating with Existing Projects

This workflow works with existing codebases:

1. Run `./one-time-setup.sh` in your existing project
2. During architecture phase, describe existing tech stack
3. PRD stories will integrate with existing code
4. Ralph loop will follow existing patterns (via AGENTS.md files)

## Claudeception: Continuous Learning

### Overview

Claudeception is a continuous learning system that extracts reusable knowledge from your work sessions and creates new skills automatically. Each project makes your template smarter by capturing patterns, learnings, and insights.

### What Gets Captured

As you work through projects, Claudeception automatically identifies:

- **Patterns discovered** - Reusable code patterns, architectural decisions
- **Gotchas encountered** - Edge cases, common mistakes, platform quirks
- **Problem-solving approaches** - Debugging strategies that worked
- **Best practices** - Conventions that improved code quality
- **Tool usage** - Effective ways to use frameworks, libraries, or tools

### How to Use Claudeception

**Automatic Capture (during build):**
```bash
# Claudeception runs automatically during Phase 6 (build)
# After each story completion, it:
# 1. Reviews changes made
# 2. Extracts learnings
# 3. Appends to progress.txt
```

**Manual Extraction:**
```bash
# In Claude Code, run:
/claudeception

# Or ask naturally:
# "What did we learn from fixing that bug?"
# "Save this debugging approach as a skill"
# "Extract a skill from this session"
```

### Output Locations

**progress.txt** - Session-specific learnings:
```markdown
## [US-015] - Implement Authentication

**Date**: 2026-01-21 14:30
**Status**: ✓ Complete

### What Was Done
- Implemented JWT authentication with refresh tokens
- Created auth middleware for protected routes
- Added password hashing with bcrypt

### Learnings for Future Iterations
- JWT tokens stored in httpOnly cookies for security
- Refresh token rotation implemented in auth middleware
- Password hashing uses bcrypt with cost factor 12
```

**AGENTS.md** - Directory-specific patterns:
```markdown
# src/auth/

## Authentication Patterns

### Token Management
- Access tokens expire in 15 minutes
- Refresh tokens expire in 7 days with rotation
- Tokens stored in httpOnly cookies, not localStorage

### Password Security
- Use bcrypt with cost factor 12
- Minimum password length: 8 characters
- Require: 1 uppercase, 1 lowercase, 1 number, 1 special char
```

**New Skills** - Major discoveries:
```
skills/
  └── jwt-authentication-patterns/
      └── SKILL.md
```

### Best Practices for Learning Capture

**Be specific:**
```
❌ "Fixed the bug"
✅ "Race condition in useEffect - cleanup function wasn't canceling pending API calls"
```

**Include context:**
```
❌ "Use Redux for state"
✅ "Use Redux for global state shared across 3+ components; Context API for single-tree state"
```

**Document the "why":**
```
❌ "Changed timeout to 5000ms"
✅ "Increased timeout to 5000ms because third-party API takes 3-4s to respond under load"
```

**Add code examples:**
```markdown
### React State Updates in Callbacks

Gotcha: State updates in event handlers need useCallback wrapper to avoid stale closures.

Solution:
```typescript
const handleClick = useCallback(() => {
  setCount(c => c + 1);  // Use updater function
}, []);
```
```

### Reviewing and Approving Learnings

The `review-learnings.sh` script helps you review and approve captured learnings before they're applied to documentation (US-006b):

```bash
# Review all pending learnings
./lib/review-learnings.sh
```

**What it does:**
- Extracts all learning entries from progress.txt that haven't been reviewed
- Shows each learning with full context (story ID, date, what was done, learnings)
- Prompts for action on each entry

**Review options:**
- **(a) Approve** - Marks the learning with `[APPROVED]` tag for future application to SKILL.md/AGENTS.md files
- **(r) Reject** - Marks with `[REJECTED: reason]` tag, keeping it in progress.txt but preventing application
- **(s) Skip** - Leaves the learning unmarked for later review
- **(q) Quit** - Stops the review process and saves any changes made so far

**Workflow:**
1. Learnings are captured to progress.txt after each story (US-006a)
2. Periodically run `./lib/review-learnings.sh` to review accumulated learnings
3. Approve valuable insights that should update documentation
4. Reject learnings that are too specific, temporary, or not useful for future iterations
5. Run `./lib/apply-learnings.sh` to apply approved learnings to skill files (US-006c)

**Output:**
- Creates `progress.txt.backup` before making changes
- Updates progress.txt with approval/rejection tags
- Shows summary: number of approved, rejected, and skipped learnings

**When to review:**
- After completing multiple stories (batch review)
- Before applying learnings to documentation (US-006c)
- When cleaning up progress.txt (US-016)
- Anytime you want to filter captured insights

### Applying Approved Learnings to Skills

After reviewing and approving learnings, the `apply-learnings.sh` script helps you update SKILL.md and AGENTS.md files with approved knowledge (US-006c):

```bash
# Apply approved learnings to documentation
./lib/apply-learnings.sh
```

**What it does:**
- Extracts all `[APPROVED]` learnings from progress.txt (not yet marked `[APPLIED]`)
- Presents each learning interactively with context
- Suggests appropriate target files based on learning content
- Creates timestamped backups before modifications
- Appends learnings to chosen files
- Marks applied learnings with `[APPLIED]` tag
- Logs all changes to `logs/apply-learnings.log`

**Interactive workflow:**
1. Script displays each approved learning with story ID and title
2. Shows truncated content (first 30 lines) with full details in progress.txt
3. Suggests target files based on keywords:
   - Skill-specific learnings → `skills/[skill-name]/SKILL.md`
   - Architectural patterns → `AGENTS.md`
   - Directory-specific patterns → `[dir]/AGENTS.md`
4. Prompts for action:
   - **(a) Apply** - Apply to a file (specify path or use suggestion)
   - **(s) Skip** - Skip this learning for now
   - **(q) Quit** - Save progress and exit

**Application process:**
1. Choose a target file (or press Enter for default AGENTS.md)
2. Script creates backup: `.backups/[filename].[timestamp].backup`
3. If file doesn't exist, prompts to create it with basic structure
4. Appends learning to the file under "## Learning from [STORY-ID]"
5. Marks the learning as `[APPLIED]` in progress.txt
6. Logs the change with timestamp

**Backup and recovery:**
- All backups saved to `.backups/` directory with timestamps
- Each modification logged to `logs/apply-learnings.log`
- Can restore from backups if incorrect application
- Progress.txt also backed up before marking entries as applied

**File suggestions:**
The script analyzes learning content for keywords and suggests appropriate files:
- "claudeception" → `skills/claudeception/SKILL.md`
- "browser automation", "agent-browser" → `skills/agent-browser/SKILL.md`
- "compound-engineering" → `skills/compound-engineering/SKILL.md`
- "architecture", "pattern", "code organization" → `AGENTS.md`
- "lib/", "helper script" → `lib/AGENTS.md`

**When to apply:**
- After approving several learnings via review-learnings.sh
- When you want to consolidate patterns into documentation
- Periodically to keep skill files synchronized with discoveries
- Before starting new projects to ensure documentation is current

**Example output:**
```
════════════════════════════════════════════════
          Apply Approved Learnings to Skills
════════════════════════════════════════════════

Found 3 approved learning(s) to process.

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Learning from: [US-002] - Integrate Claudeception Skill
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

**Pattern: Skill Integration**
- Skills follow structure: skills/[skill-name]/SKILL.md
- SKILL.md should be comprehensive with examples
- Test skill loading via Skill tool

Suggested files to update: skills/claudeception/SKILL.md

What would you like to do?
  (a) Apply to a file
  (s) Skip this learning
  (q) Quit and save progress

Your choice: a

Enter file path (or press Enter for AGENTS.md): skills/claudeception/SKILL.md
Created backup: .backups/SKILL.md.20260121_153045.backup
✓ Applied learning to skills/claudeception/SKILL.md

════════════════════════════════════════════════
Summary:
  Applied:  2
  Skipped:  1

Backups saved in: .backups/
Change log: logs/apply-learnings.log
════════════════════════════════════════════════
```

**Complete self-updating workflow:**
1. **Capture** (US-006a) - Learnings recorded to progress.txt after each story
2. **Review** (US-006b) - Approve/reject learnings via `./lib/review-learnings.sh`
3. **Apply** (US-006c) - Update skills via `./lib/apply-learnings.sh`
4. **Compound** - Future iterations benefit from updated documentation

### Integration with Build Phase

During autonomous builds, Claudeception:

1. **After each story** - Extracts learnings and appends to progress.txt
2. **At iteration end** - Consolidates repetitive patterns
3. **Identifies new skills** - Creates SKILL.md files for major discoveries
4. **Updates AGENTS.md** - Adds patterns to modified directories

### Examples of Good Learnings

**Pattern Discovery:**
```markdown
## Database Connection Pooling

The codebase uses a singleton pattern for DB connections in db/connection.ts.
All queries should use getConnection() rather than creating new connections.

Example:
import { getConnection } from '@/db/connection';
const result = await getConnection().query(...);
```

**Debugging Insight:**
```markdown
## API Rate Limiting Detection

When API calls fail silently, check for rate limit headers:
- X-RateLimit-Remaining: 0 indicates rate limiting
- Add exponential backoff with jitter
- Log rate limit resets for visibility
```

**Architecture Decision:**
```markdown
## State Management Choice

For this project, using:
- React Query for server state (caching, refetching)
- Zustand for client-only UI state (modals, theme)

Reasoning: Separates concerns, avoids Redux boilerplate for small app
```

### Skill Evolution Over Time

```
Session 1: Discover API uses cursor-based pagination
Session 3: Learn cursor pagination requires indexed columns
Session 7: Extract "Pagination Patterns" skill with complete guidance
```

This creates a virtuous cycle where each project improves the template.

### Related User Stories

- **US-002** - Integrate Claudeception skill (foundational)
- **US-006a** - Capture learnings in progress.txt
- **US-006b** - User review and approval workflow
- **US-006c** - Apply approved updates to skills
- **US-016** - Progress consolidation tool

For detailed Claudeception documentation, see: `skills/claudeception/SKILL.md`

## Agent-Browser: Browser Automation

### Overview

Agent-Browser provides browser automation capabilities, allowing Claude Code to control a web browser, test UI functionality, extract information from web pages, and verify user flows—all through natural language instructions.

### Why Browser Automation?

Modern web development requires testing user interfaces, forms, navigation flows, and interactive features. Traditional browser automation tools (Playwright, Selenium) require writing test scripts. Agent-Browser skills let you describe what to test in plain English, and Claude handles the automation.

### Available Implementations

Two main browser automation skills are available:

**1. Dev-Browser (by SawyerHood)**
- Persistent browser state across interactions
- LLM-friendly DOM snapshots
- Optional Chrome extension
- ~4 minutes per task, $0.88 cost

**2. Agent-Browse (by Browserbase)**
- Powered by Stagehand AI framework
- Natural language instructions
- Context-efficient
- Seamless Claude Code integration

### Installation

**Dev-Browser:**
```bash
/plugin marketplace add sawyerhood/dev-browser
/plugin install dev-browser@sawyerhood/dev-browser
```

**Agent-Browse:**
```bash
/plugin marketplace add browserbase/agent-browse
/plugin install agent-browse@browserbase
export ANTHROPIC_API_KEY="your-api-key"
```

Both require Chrome browser installed. Restart Claude Code after installation.

### When to Use

Use Agent-Browser when you need to:

**Frontend Testing:**
- "Test the signup flow on localhost:3000"
- "Verify the dark mode toggle works"
- "Check if form validation displays correctly"

**Debugging UI Issues:**
- "Go to the dashboard and figure out why the save button isn't working"
- "Reproduce the bug where the modal doesn't close"
- "Check console errors on the checkout page"

**Web Scraping & Information Extraction:**
- "Go to Hacker News, get top post comments, and summarize"
- "Extract all product names and prices from example.com/products"
- "Check the latest release notes on the project's GitHub"

**User Flow Testing:**
- "Complete the checkout process and verify confirmation email"
- "Test login flow with invalid credentials and check error messages"
- "Verify the multi-step form saves progress correctly"

### Usage Examples

#### Example 1: Testing During Development

```bash
# After implementing US-007 (user registration)
# In Claude Code:
```

**User**: "Test the registration form at localhost:3000/signup with valid and invalid inputs"

**Claude will**:
1. Navigate to the signup page
2. Test with valid email/password
3. Test with invalid formats
4. Check validation messages
5. Verify form submission
6. Report results

#### Example 2: Debugging a Bug

**User**: "The Export Data button on localhost:3000/dashboard isn't working. Figure out why."

**Claude will**:
1. Navigate to dashboard
2. Locate Export Data button
3. Inspect button properties and handlers
4. Click and observe behavior
5. Check console errors
6. Diagnose and suggest fixes

#### Example 3: Verification Before Commit

**User**: "Before I commit, verify that all user stories marked complete actually work on localhost:3000"

**Claude will**:
1. Read prd.json for completed stories
2. Test each story's acceptance criteria
3. Report any failures
4. Suggest fixes if needed

### Integration with Build Phase

**During story implementation:**
```markdown
1. Implement feature
2. Use agent-browser to test manually: "Test feature X on localhost:3000"
3. Fix any issues found
4. Run quality checks
5. Commit
```

**In quality checks:**
```json
{
  "qualityChecks": [
    "npm run typecheck",
    "npm run lint",
    "npm test",
    "claude-test-browser localhost:3000"
  ]
}
```

**In progress.txt:**
```markdown
## [US-012] - Shopping Cart Feature

### What Was Done
- Implemented add to cart functionality
- Tested with agent-browser across different scenarios

### Learnings for Future Iterations
- Shopping cart state persists across page refreshes
- Cart icon updates immediately on add (tested with browser automation)
- Edge case: Adding same item twice increments quantity (verified visually)
```

### Best Practices

**1. Be Specific with URLs:**
```
✅ "Test localhost:3000/login"
❌ "Test the login page"
```

**2. Test Incrementally:**
```
✅ "Test the form validation first, then submission"
❌ "Test everything on the page"
```

**3. Verify After Changes:**
```
# After fixing a bug
"Verify the fix works on localhost:3000/problematic-page"
```

**4. Document Findings:**
```
"Test the checkout flow and save results to test-results.md"
```

**5. Use with Quality Checks:**
```
# Before committing
"Run browser tests to ensure no regressions"
```

### Common Use Cases in This Template

**Phase 6 (Build) - Story Verification:**
- After implementing a story, use agent-browser to verify acceptance criteria
- Test user flows visually before marking complete
- Catch UI bugs that unit tests miss

**Frontend User Stories:**
- Any story involving UI, forms, navigation, or user interaction
- Stories with acceptance criteria like "user can click X and see Y"
- Visual design verification (colors, layouts, responsiveness)

**Bug Reproduction:**
- When progress.txt mentions UI bugs, use agent-browser to reproduce
- Capture screenshots or error messages
- Verify fixes work visually

### Troubleshooting

**Browser doesn't launch:**
```bash
# Check Chrome installation
which google-chrome || which chrome

# Check plugin installation
/plugin list

# Restart Claude Code
```

**Elements not found:**
- Page may not be fully loaded (wait longer)
- Element may be in iframe or shadow DOM
- Use more specific descriptions

**Timeouts:**
- Slow network or heavy JavaScript apps
- Split complex interactions into smaller steps
- Increase timeout if configurable

**API Key Errors (agent-browse):**
```bash
# Verify API key
echo $ANTHROPIC_API_KEY

# Set if missing
export ANTHROPIC_API_KEY="your-key"
```

### Advanced Features

**Persistent Sessions (dev-browser):**
```
1. "Log into localhost:3000" (session starts)
2. "Go to settings" (still logged in)
3. "Change theme" (same session)
```

**Structured Data Extraction:**
```
"Extract all products as JSON: {name, price, inStock}"
```

**Multi-Step Workflows:**
```
"Test complete checkout: add 3 items, enter shipping, submit, verify confirmation"
```

### Resources

- Dev-Browser: https://github.com/SawyerHood/dev-browser
- Agent-Browse: https://github.com/browserbase/agent-browse
- Claude Code Skills: https://code.claude.com/docs/en/skills
- Full documentation: `skills/agent-browser/SKILL.md`

### Related User Stories

- **US-003** - Integrate Agent-Browser Skill (foundational)
- **US-014** - End-to-end test project
- **US-019** - Skill testing framework
- **US-027** - Handle missing dependencies

## Compound Engineering: Making Work Easier Over Time

### Overview

Compound Engineering is a methodology and plugin for Claude Code that fundamentally inverts traditional software development. Instead of accumulating complexity and technical debt, each unit of engineering work makes subsequent units **easier**—not harder.

**Core Philosophy:** "Each unit of engineering work should make subsequent units easier—not harder." — Kieran Klaassen, Every

### The Problem with Traditional Development

Traditional development tends to compound negatively:
- Each feature adds complexity
- Technical debt accumulates
- The codebase becomes harder to modify
- Development slows over time
- Bugs multiply

Compound Engineering reverses this trend through systematic planning, comprehensive review, and knowledge capture.

### The Compound Engineering Cycle

The methodology follows a four-stage iterative process:

```
Plan → Work → Review → Compound → Repeat
```

Each cycle builds on the previous:
- **Plans** inform future plans with architectural patterns
- **Reviews** catch more issues and document learnings
- **Patterns** get documented and reused
- **Knowledge** compounds over time

### The 80/20 Principle

Compound Engineering allocates effort asymmetrically:
- **80%** toward planning and review
- **20%** toward actual implementation

This inverts the traditional approach where most time is spent coding. By catching flaws at the planning stage, changes remain cheap and architectural quality stays high.

### Installation

```bash
/plugin marketplace add https://github.com/kieranklaassen/compound-engineering-plugin
/plugin install compound-engineering
```

Restart Claude Code after installation.

### Four Core Commands

#### 1. `/workflows:plan` - Detailed Planning

Convert feature ideas into detailed implementation strategies.

**Use this when:**
- Starting a new feature or significant change
- Breaking down complex requirements
- Designing system architecture
- Planning multi-step engineering tasks

**What it does:**
- Analyzes requirements and constraints
- Researches existing patterns in the codebase
- Generates detailed implementation plan
- Identifies potential issues early
- Creates actionable task breakdown

**Example:**
```
/workflows:plan

I want to add user authentication with JWT tokens. The system should support
login, logout, token refresh, and role-based access control.
```

#### 2. `/workflows:work` - Structured Execution

Execute plans using worktrees and task management.

**Use this when:**
- Ready to implement an approved plan
- Need structured task tracking during implementation
- Working on changes in isolation (git worktrees)
- Want automated progress tracking

**What it does:**
- Creates git worktree for isolated development
- Breaks plan into executable tasks
- Tracks progress with todo list
- Manages implementation workflow
- Ensures quality checks pass before merging

**Example:**
```
/workflows:work

Execute the authentication plan from issue #123
```

#### 3. `/workflows:review` - Multi-Agent Review

Conduct comprehensive code assessments before merging.

**Use this when:**
- Implementation is complete
- Ready to merge changes
- Want comprehensive code review
- Need to catch issues before production

**What it does:**
- Runs multiple specialized review agents in parallel:
  - Security review agent
  - Performance review agent
  - Code quality review agent
  - Documentation review agent
- Identifies potential bugs and vulnerabilities
- Suggests improvements
- Validates against best practices
- Ensures tests pass and coverage is adequate

**Example:**
```
/workflows:review

Review the authentication implementation in branch feature/jwt-auth
```

#### 4. `/workflows:compound` - Knowledge Capture

Record insights to streamline subsequent work.

**Use this when:**
- Completing a feature or story
- After fixing a significant bug
- Discovering useful patterns or gotchas
- Want to improve future iterations

**What it does:**
- Extracts reusable patterns from completed work
- Updates CLAUDE.md with project-specific guidelines
- Documents architectural decisions
- Records common pitfalls and solutions
- Updates skill files with new knowledge
- Creates compounding improvements for future work

**Example:**
```
/workflows:compound

Capture learnings from the JWT authentication implementation:
- Token storage patterns
- Refresh token flow design
- Security considerations we discovered
```

### Integration with This Template

Compound Engineering aligns perfectly with this template's autonomous workflow:

#### Phase 2: PRD Generation
Use `/workflows:plan` after the product interview to create detailed user stories and acceptance criteria with architectural context.

#### Phase 6: Build Phase
The autonomous build loop embodies compound engineering principles:
- One story at a time (focused work)
- Quality checks before commit (review)
- progress.txt updates (compound knowledge)
- AGENTS.md updates (pattern capture)

#### Between Stories
Use `/workflows:compound` after completing each story to capture learnings that make the next story easier.

#### Before Merging
Use `/workflows:review` to catch issues early with multi-agent review.

### Voice-to-Feature Pipeline

At companies like Every, engineers use compound engineering with voice input:

1. Speak feature idea into Claude Code
2. Claude runs research and creates detailed plan
3. Parallel agents execute in multiple terminals:
   - Agent 1: Frontend implementation
   - Agent 2: Backend API
   - Agent 3: Test writing
   - Agent 4: Documentation
4. Human reviews architecture (not syntax)
5. Knowledge captured for future work

### Best Practices

**1. Plan Before Coding**

Always start with `/workflows:plan` for non-trivial features. Spend time on architecture. A well-designed plan makes implementation straightforward.

**2. Review Comprehensively**

Use `/workflows:review` before every merge. Multiple specialized agents catch different types of issues. Early detection saves debugging time.

**3. Capture Knowledge Systematically**

Run `/workflows:compound` after completing each story. Document patterns while they're fresh. Your future self will thank you.

**4. Use Parallel Execution**

Leverage multiple terminals for parallel agent work:
- Terminal 1: Frontend implementation
- Terminal 2: Backend API development
- Terminal 3: Test writing
- Terminal 4: Documentation updates

**5. Trust the Process**

The 80/20 split feels counterintuitive at first. Resist the urge to "just start coding." Proper planning makes implementation easier, not slower.

### When to Use Compound Engineering

**Best Use Cases:**

1. **Complex Multi-Step Projects**
   - Features requiring architectural design
   - Changes affecting multiple systems
   - Integration of new technologies
   - Large refactoring efforts

2. **Team Collaboration**
   - Parallel development by multiple agents
   - Distributed task execution
   - Maintaining consistent code quality
   - Knowledge sharing across iterations

3. **Long-Term Codebases**
   - Projects that will evolve over time
   - Systems requiring maintainability
   - Codebases with multiple contributors
   - Products with frequent iterations

4. **Quality-Critical Systems**
   - Applications requiring thorough review
   - Security-sensitive implementations
   - Performance-critical code
   - Production systems with high uptime requirements

**When NOT to Use:**
- Single-file quick fixes
- Trivial bug fixes
- Proof-of-concept throwaway code
- Learning exercises or experiments

### Example Workflow

```bash
# 1. Plan a complex feature
/workflows:plan

Add real-time notifications system with WebSocket support,
browser notifications, and notification history.

# 2. Review plan, then execute
/workflows:work

Implement the notification system from the approved plan

# 3. After implementation, review
/workflows:review

Multi-agent review of notification system implementation

# 4. Capture learnings
/workflows:compound

Document WebSocket patterns:
- Connection management and reconnection logic
- Event serialization approach
- Browser notification permission handling
- State synchronization between clients
```

### Integration with Claudeception

Compound Engineering and Claudeception work together synergistically:

**Compound Engineering** provides the workflow structure:
- How to plan work
- How to execute systematically
- How to review comprehensively

**Claudeception** provides the learning extraction:
- Identifies what knowledge is reusable
- Converts learnings into skill updates
- Manages skill evolution over time

Use them together:
```bash
# After completing work with compound engineering
/workflows:compound  # Capture immediate learnings

# Periodically review and extract skills
/claudeception       # Convert learnings into reusable skills
```

### Technical Requirements

- **Claude Code** (required) - Base platform
- **Git** (required) - For worktree management
- **Multiple terminal sessions** (recommended) - For parallel execution
- **Voice input tools** (optional) - For efficiency
- **Claude Code Max subscription** (recommended) - For best model access

### Troubleshooting

**Plugin Not Found After Installation:**
```bash
# Restart Claude Code
# Then verify installation
/plugin list
```

**Commands Not Working:**
```bash
# Check plugin is installed
/plugin list
# Should show "compound-engineering"
```

**Workflows Failing:**
Ensure you have:
1. Git repository initialized
2. Working directory is clean
3. Sufficient permissions for creating worktrees

**Review Taking Too Long:**
- Review agents run in parallel but can take time for large changes
- Consider breaking large changes into smaller pieces
- Review incrementally during implementation

### Why This Matters

Traditional development is a depreciating asset. Each feature adds complexity. The codebase becomes harder to work with. Modifications take longer. Bugs multiply.

Compound Engineering turns software development into an **appreciating asset**. Each feature:
- Documents patterns for reuse
- Improves tooling for future work
- Captures knowledge systematically
- Makes the next feature easier

The result: development **accelerates** over time rather than slowing down. The codebase becomes **easier** to work with, not harder. Quality **improves** with each iteration.

### Resources

- **GitHub Repository:** [EveryInc/compound-engineering-plugin](https://github.com/kieranklaassen/compound-engineering-plugin)
- **Article:** [Compound Engineering With Claude Code](https://www.thisisuncharted.co/p/ai-agents-100x-engineers-every)
- **Anthropic Documentation:** [Claude Code Skills](https://code.claude.com/docs/en/skills)
- **Full Documentation:** `skills/compound-engineering/SKILL.md`

### Related User Stories

- **US-004** - Integrate Compound-Engineering Skill (foundational)
- **US-002** - Claudeception skill (learning extraction)
- **US-006a** - Capture learnings in progress.txt
- **US-018** - Ralph autonomous build loop

---

## React Best Practices: Build Performant React Applications

### What Is It?

The React Best Practices skill provides comprehensive optimization patterns for React and Next.js applications, curated by Vercel based on over 10 years of production experience. It contains 40+ rules organized into 8 priority categories, from eliminating waterfalls to advanced rendering patterns.

### Why Use It?

React performance issues typically fall into these categories:
1. **Waterfalls** - Sequential data loading multiplies network latency (biggest impact)
2. **Bundle bloat** - Shipping unnecessary code slows initial load
3. **Unnecessary re-renders** - Wasted computation degrades responsiveness
4. **Server inefficiency** - Poor server-side patterns increase database load

Following these practices prevents common pitfalls and ensures your React applications perform well at scale.

### When to Use This Skill

Reference React best practices when:
- Writing new React components or Next.js pages
- Implementing data fetching (client or server-side)
- Reviewing code for performance issues
- Refactoring existing React/Next.js code
- Optimizing bundle size or load times
- Building production-ready React applications

### The 8 Priority Categories

**1. Eliminating Waterfalls (CRITICAL)**
- Defer `await` until needed
- Parallelize with `Promise.all()`
- Handle partial dependencies
- Implement Suspense boundaries

**2. Bundle Size Optimization (CRITICAL)**
- Avoid barrel file imports
- Use dynamic imports for heavy components
- Defer third-party scripts
- Conditional module loading

**3. Server-Side Performance (HIGH)**
- Per-request deduplication with `React.cache()`
- Parallel data fetching via component composition
- Minimize serialized props

**4. Client-Side Data Fetching (MEDIUM-HIGH)**
- SWR for automatic deduplication
- Passive event listeners for scroll/touch

**5. Re-render Optimization (MEDIUM)**
- Extract to memoized components
- `useMemo` for expensive calculations
- Use transitions for non-urgent updates
- Lazy state initialization

**6. Rendering Performance (MEDIUM)**
- `content-visibility` for long lists
- Conditional rendering over `display: none`

**7. JavaScript Performance (LOW-MEDIUM)**
- Cache expensive lookups
- Use Set/Map for fast lookups

**8. Advanced Patterns (LOW)**
- `useCallback` for stable references
- Event handler refs

### Key Patterns with Examples

#### Eliminating Waterfalls

```typescript
// ❌ Sequential: 3 network round trips
async function getData() {
  const user = await fetchUser()
  const posts = await fetchPosts()
  const comments = await fetchComments()
  return { user, posts, comments }
}

// ✅ Parallel: 1 round trip
async function getData() {
  const [user, posts, comments] = await Promise.all([
    fetchUser(),
    fetchPosts(),
    fetchComments()
  ])
  return { user, posts, comments }
}
```

#### Bundle Size Optimization

```typescript
// ❌ Imports entire library tree
import { Button, Card, Modal } from '@ui/components'

// ✅ Only includes Button component
import Button from '@ui/components/Button'
```

#### Server-Side Performance

```typescript
import { cache } from 'react'

// ✅ Deduplicated per request
const getUser = cache((userId: string) => {
  return db.users.findUnique({ where: { id: userId } })
})

// Multiple components calling getUser('123') = 1 database query
```

#### Re-render Optimization

```typescript
// ✅ Memoized component skips re-render
const MemoizedList = memo(ExpensiveList)

function Parent() {
  const [count, setCount] = useState(0)
  const items = useMemo(() => generateItems(), [])

  return (
    <>
      <button onClick={() => setCount(c => c + 1)}>Count: {count}</button>
      <MemoizedList items={items} />
    </>
  )
}
```

### Integration with This Template

#### During PRD Generation (Phase 2)

When using the React tech stack:
- User stories reference performance patterns when applicable
- Acceptance criteria include performance considerations
- Example: "Implement user list with pagination and memoization"

#### During Build Phase (Phase 6)

When building React features:
1. Apply waterfall elimination patterns to data fetching
2. Use dynamic imports for heavy components
3. Implement proper memoization for expensive operations
4. Follow server-side best practices for Next.js server components

#### Quality Checks

React/Next.js projects should include:
- Bundle size analysis: `npm run build` and check output
- Lighthouse performance scores
- React DevTools Profiler for re-render analysis

Add these to your `prd.json` quality checks:

```json
{
  "qualityChecks": [
    "npm run typecheck",
    "npm run lint",
    "npm test",
    "npm run build && ls -lh .next/static/chunks/*.js"
  ]
}
```

### Best Practices Summary

**Critical (Fix First)**:
1. Parallelize independent async operations with `Promise.all()`
2. Use direct imports instead of barrel files
3. Dynamic import heavy components
4. Defer awaits until actually needed

**High Priority**:
1. Use `React.cache()` for server-side deduplication
2. Minimize serialized props to client components
3. Implement Suspense boundaries for parallel loading

**Medium Priority**:
1. Memoize expensive components and calculations
2. Use transitions for non-urgent updates
3. Implement passive event listeners for scroll/touch

**Ongoing**:
1. Monitor bundle size with each build
2. Profile re-renders with React DevTools
3. Measure Core Web Vitals in production
4. Update practices as React evolves

### When NOT to Apply

- **Premature optimization**: Don't optimize until you measure a problem
- **Over-memoization**: `memo()` and `useMemo()` have overhead
- **Simple components**: Small, fast components don't need optimization
- **Prototypes**: Focus on functionality first, optimize later

### Common Pitfalls

1. **Over-parallelization**: Too many parallel requests can overwhelm servers
2. **Stale memoization**: Forgetting to include dependencies in dependency arrays
3. **Bundle splitting**: Too many dynamic imports increase request count
4. **Cache invalidation**: Not updating cached data when underlying data changes

### Installation (Optional)

The official Vercel skill can be installed via:

```bash
npx skills add @vercel/react-best-practices
```

Or reference the included guide directly in your projects.

### Resources

- **GitHub Repository:** [vercel-labs/agent-skills](https://github.com/vercel-labs/agent-skills/tree/main/skills/react-best-practices)
- **Vercel Blog:** [Introducing React Best Practices](https://vercel.com/blog/introducing-react-best-practices)
- **React Documentation:** [react.dev](https://react.dev)
- **Next.js Documentation:** [nextjs.org/docs](https://nextjs.org/docs)
- **Full Documentation:** `skills/react-best-practices/SKILL.md`

### Related User Stories

- **US-005** - Add React Best Practices Integration (this story)
- **US-007** - Tech stack selection (enables React stack)
- **US-008** - Configure quality checks based on tech stack

---

## Additional Resources

- **Original Workflow**: https://github.com/rohunj/claude-build-workflow
- **Ralph Loop Concept**: Based on autonomous iteration patterns
- **Claude Code**: https://claude.ai/code

## FAQ

**Q: How long does the full workflow take?**
A: Discovery through validation: 2-4 hours. Build phase: depends on project size (could be hours to days for autonomous building).

**Q: Can I pause and resume?**
A: Yes! The workflow saves state. Run `./workflow.sh` to resume.

**Q: What if I don't like the generated PRD?**
A: Edit `tasks/prd.md` directly or re-run Phase 2 with more specific guidance.

**Q: Can I skip phases?**
A: Technically yes, but not recommended. Each phase builds on the previous.

**Q: Does this work for mobile apps?**
A: Yes, just specify mobile in discovery phase and choose appropriate tech stack in architecture.

**Q: What if my project is too large?**
A: Start with MVP scope in discovery. You can always run the workflow again for v2 features.

**Q: Can I add stories mid-build?**
A: Yes, edit `prd.json` and Ralph will pick them up. Set `passes: false` for new stories.

**Q: What if quality checks keep failing?**
A: Check progress.txt for errors. You may need to adjust acceptance criteria or fix environment issues manually.

---

**Happy Building!** 🚀
