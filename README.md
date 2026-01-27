# Claude Build Workflow

A complete product development workflow that transforms ideas into working code through systematic planning and autonomous building.

Inspired by [claude-build-workflow](https://github.com/rohunj/claude-build-workflow) and [snarktank/ralph](https://github.com/snarktank/ralph), adapted for Claude Code in VSCode terminal.

## What This Is

This project provides a **full workflow** from product idea to working application:

1. **Discovery Interview** - Structured questions to capture your product vision
2. **PRD Generation** - Transform interview into detailed requirements with user stories
3. **Architecture Planning** - Design tech stack, database, and API structure
4. **Edge Case Analysis** - Identify missing scenarios across 7 critical categories
5. **Story Validation** - Ensure stories are ready for autonomous building
6. **Autonomous Build** - Ralph loop implements stories iteratively with quality gates

## Features

- **🎯 Tech Stack Selection** - Choose your stack (Node.js, Python, React, Go, etc.) and quality checks auto-configure
- **📄 Non-Code Project Support** - Works great for documentation, research, and content creation projects
- **🔄 Self-Updating System** - Captures learnings and improves skills over time (via Claudeception)
- **✅ Automatic Quality Checks** - Linting, type checking, and tests configured based on your tech stack
- **📚 Rich Skill Library** - Includes Claudeception, Agent-Browser, and Compound-Engineering skills
- **🤖 Fully Autonomous Building** - Ralph loop runs unattended with pre-approved permissions, safe for local git-tracked development
- **📝 Smart Documentation** - Auto-generates and maintains AGENTS.md and progress.txt
- **🌐 Offline-Ready** - Works offline with automatic fallback to cached resources (see [OFFLINE-WORK.md](docs/OFFLINE-WORK.md))

## Quick Start

### Complete Workflow (Idea → Code)

```bash
# One-time setup
./one-time-setup.sh

# Run the full workflow
./workflow.sh
```

**On first run**, you'll select your tech stack (Node.js, Python, React, etc.). This configures quality checks automatically.

The workflow then guides you through all 6 phases interactively. See [WORKFLOW.md](WORKFLOW.md) for detailed documentation.

### Ralph Loop Only (Just the Build Phase)

If you already have a `prd.json`, you can skip directly to autonomous building:

```bash
# Complete all stories, max 10 iterations
./ralph-loop.sh

# Complete all stories, max 20 iterations
./ralph-loop.sh 20

# Complete just 3 stories, max 20 iterations
./ralph-loop.sh 20 3
```

## How It Works - Full Workflow

```
Phase 1: Discovery Interview
└─ Answer structured questions about your product
└─ Output: tasks/interview-notes.md

Phase 2: Generate PRD
└─ Transform interview into detailed user stories
└─ Output: tasks/prd.md

Phase 3: Architecture Planning
└─ Design tech stack and architecture
└─ Output: tasks/architecture.md

Phase 4: Edge Case Analysis
└─ Identify missing scenarios (auth, validation, errors, etc.)
└─ Output: Updated tasks/prd.md

Phase 5: Story Validation
└─ Ensure stories meet quality standards
└─ Output: tasks/story-quality-report.md

Phase 6: Autonomous Build
└─ Convert PRD to JSON and launch Ralph loop
└─ Output: Working application
```

## Ralph Loop (Phase 6) Overview

Ralph Loop automates software development by:

1. Reading tasks from `prd.json`
2. Spawning Claude Code to implement one task at a time
3. Running quality checks (typecheck, lint, tests)
4. Committing passing code
5. Updating progress and learnings
6. Repeating until all tasks are complete

Each iteration starts with **fresh context**. Memory persists through:
- **Git commits** (previous implementations)
- **progress.txt** (accumulated learnings)
- **prd.json** (task completion status)

This prevents context degradation while maintaining project continuity.

## Quick Start

### 1. Setup

Make sure you have Claude Code installed and configured:
```bash
npm install -g @anthropic-ai/claude-code
```

### 2. Configure Your Project

Edit `prd.json` with your project requirements:
```json
{
  "project": {
    "name": "My App",
    "description": "What I'm building",
    "tech_stack": ["TypeScript", "React"]
  },
  "stories": [
    {
      "id": "STORY-001",
      "priority": 1,
      "title": "Setup project",
      "description": "Initialize project structure",
      "acceptance_criteria": ["Criterion 1", "Criterion 2"],
      "passes": false
    }
  ],
  "quality_checks": {
    "typecheck": "npm run typecheck",
    "lint": "npm run lint",
    "test": "npm test"
  }
}
```

### 3. Run the Loop

```bash
./ralph-loop.sh [max_iterations]
```

Default is 10 iterations. Example:
```bash
./ralph-loop.sh 20  # Run up to 20 iterations
```

### 4. Monitor Progress

The loop will:
- Display each iteration's progress
- Show Claude Code's output in real-time
- Automatically stop when all tasks are complete
- Archive runs when you switch git branches

## How It Works

### Iteration Cycle

Each iteration follows this workflow:

```
1. Claude Code reads prd.json and progress.txt
2. Selects highest priority incomplete task
3. Implements the task
4. Runs quality checks
5. Updates documentation (progress.txt, AGENTS.md)
6. Commits changes
7. Marks task complete in prd.json
8. Checks if all tasks done
```

### Memory System

#### Git Commits
Each successful implementation is committed with structured messages:
```
feat: [STORY-ID] brief description

- Implementation detail 1
- Implementation detail 2

Tests: passing
Checks: all passing
```

#### progress.txt
Maintains two sections:
1. **Codebase Patterns** - General, reusable patterns discovered
2. **Iteration History** - Append-only log of each iteration's learnings

#### AGENTS.md Files
Directory-specific guidance for future iterations:
- Architecture patterns
- Testing conventions
- Common gotchas
- Dependency usage

## File Structure

```
.
├── workflow.sh           # Main workflow orchestrator
├── one-time-setup.sh     # One-time project initialization
├── ralph-loop.sh         # Phase 6: Autonomous build loop
│
├── skills/               # Claude skill prompts for each phase
│   ├── interview/        # Discovery interview questions
│   ├── prd/              # PRD generation instructions
│   ├── architecture/     # Architecture planning guide
│   ├── edge-cases/       # Edge case analysis framework
│   ├── story-quality/    # Story validation criteria
│   ├── claudeception/    # Learning extraction and skill creation
│   ├── agent-browser/    # Browser automation capabilities
│   └── compound-engineering/  # Multi-step engineering workflows
│
├── phases/               # Individual phase scripts
│   ├── 1-discover.sh     # Discovery interview
│   ├── 2-generate-prd.sh # PRD generation
│   ├── 3-architecture.sh # Architecture planning
│   ├── 4-edge-cases.sh   # Edge case analysis
│   ├── 5-validate.sh     # Story validation
│   └── 6-build.sh        # Build launcher
│
├── tasks/                # Workflow outputs
│   ├── interview-notes.md
│   ├── prd.md
│   ├── architecture.md
│   └── story-quality-report.md
│
├── lib/                  # Helper scripts
│   ├── capture-learning.sh       # Capture learnings to progress.txt
│   ├── review-learnings.sh       # Review and approve learnings
│   ├── apply-learnings.sh        # Apply approved learnings to skills
│   └── update-quality-checks.sh  # Configure quality checks for tech stack
│
├── docs/                 # Documentation
│   ├── QUALITY-CHECKS.md  # Quality check configuration guide
│   └── FAQ.md             # Frequently asked questions
│
├── prd.json              # Generated from tasks/prd.md (input to Ralph loop)
├── CLAUDE.md             # Agent instructions for autonomous building
├── WORKFLOW.md           # Detailed workflow documentation
├── CONTRIBUTING.md       # Guide for adding skills and customizing
├── progress.txt          # Build iteration history and learnings
├── AGENTS.md             # Project-wide patterns (created during build)
├── .workflow-state       # Current workflow phase
├── .template-config      # Tech stack and project configuration
├── .last-branch          # Tracks current git branch
└── archive/              # Previous run archives
```

## Completion Signal

When ALL tasks in `prd.json` have `passes: true`, Claude Code responds with:

```
<promise>COMPLETE</promise>
```

The loop detects this and exits successfully.

## Branch Management

The loop automatically archives previous runs when you switch branches:

```bash
git checkout feature-x
./ralph-loop.sh  # Creates archive/old-branch_timestamp/
```

Archives contain:
- prd.json from previous run
- progress.txt from previous run

## Tips for Success

### 1. Right-Size Your Tasks

Break large features into small, testable stories:

**Bad:**
```json
{
  "id": "STORY-001",
  "title": "Build entire authentication system"
}
```

**Good:**
```json
{
  "id": "STORY-001",
  "title": "Create user model and database schema"
},
{
  "id": "STORY-002",
  "title": "Implement signup endpoint"
},
{
  "id": "STORY-003",
  "title": "Implement login endpoint"
}
```

### 2. Set Up Quality Checks

Ensure your quality checks are configured and working:
```bash
npm run typecheck  # Should work before starting loop
npm run lint       # Should work before starting loop
npm test           # Should work before starting loop
```

### 3. Start with Git Initialized

The loop works best with git initialized:
```bash
git init
git add .
git commit -m "Initial commit"
```

### 4. Review Progress Regularly

Check `progress.txt` to see what patterns are being discovered and ensure the agent is learning effectively.

### 5. Keep PRD Updated

As requirements evolve, update `prd.json`. The agent will pick up changes in the next iteration.

## Customization

### Custom Prompt Template

Edit `CLAUDE.md` to customize the agent's workflow and instructions.

### Quality Checks

Update `prd.json` quality_checks section to match your project's commands:

```json
{
  "quality_checks": {
    "typecheck": "tsc --noEmit",
    "lint": "eslint . --ext .ts,.tsx",
    "test": "jest",
    "build": "npm run build"
  }
}
```

### Iteration Limits

Adjust max iterations based on task complexity:

```bash
./ralph-loop.sh 5   # Quick tasks
./ralph-loop.sh 20  # Complex features
./ralph-loop.sh 50  # Large projects
```

## Troubleshooting

### Loop doesn't start
- Check `prd.json` exists and is valid JSON
- Ensure `ralph-loop.sh` is executable: `chmod +x ralph-loop.sh`

### Tasks not completing
- Review quality checks - failures prevent commits
- Check `progress.txt` for error patterns
- Ensure acceptance criteria are clear and testable

### Context issues
- Each iteration is fresh - rely on git commits and docs
- Update AGENTS.md with patterns for future iterations
- Keep progress.txt consolidated patterns section updated

## Philosophy

Ralph Loop embodies these principles:

1. **Fresh Context Per Iteration** - Prevents context degradation
2. **Single Task Focus** - One story at a time ensures quality
3. **Quality Gates** - Never commit broken code
4. **Continuous Learning** - Document patterns for future iterations
5. **Incremental Progress** - Small, tested changes over big rewrites

## Documentation

- **[WORKFLOW.md](WORKFLOW.md)** - Complete workflow guide with phase-by-phase instructions
- **[CLAUDE.md](CLAUDE.md)** - Agent instructions for autonomous building (Phase 6)
- **[README.md](README.md)** - This file (project overview)

## Credits

This workflow combines concepts from:
- **[claude-build-workflow](https://github.com/rohunj/claude-build-workflow)** - Discovery, PRD, and edge case analysis phases
- **[Ralph](https://github.com/snarktank/ralph)** - Autonomous build loop pattern

Adapted and integrated for Claude Code in VSCode terminal.
