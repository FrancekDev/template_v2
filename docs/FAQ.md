# Frequently Asked Questions

## Table of Contents

1. [General Questions](#general-questions)
2. [Setup and Configuration](#setup-and-configuration)
3. [Workflow Questions](#workflow-questions)
4. [Ralph Loop (Phase 6)](#ralph-loop-phase-6)
5. [Quality Checks](#quality-checks)
6. [Skills and Learning](#skills-and-learning)
7. [Dependencies and Installation](#dependencies-and-installation)
8. [Working Offline](#working-offline)
9. [Git Workflow](#git-workflow)
10. [Troubleshooting](#troubleshooting)
11. [Advanced Usage](#advanced-usage)
12. [Getting Help](#getting-help)

---

## General Questions

### What is this template?

This is a complete product development workflow that transforms ideas into working code through 6 phases:
1. Discovery Interview
2. PRD Generation
3. Architecture Planning
4. Edge Case Analysis
5. Story Validation
6. Autonomous Building (Ralph Loop)

Each phase uses Claude Code to guide you through structured processes.

### Who is this for?

- **Solo developers** building complete applications
- **Teams** wanting structured product development
- **Anyone** who wants to transform ideas into code systematically
- **Projects** ranging from web apps to documentation sites

### How is this different from just using Claude Code?

This template provides:
- **Structured workflow** instead of ad-hoc prompting
- **Memory persistence** through git commits and progress.txt
- **Quality gates** that prevent broken code
- **Iterative building** one story at a time
- **Self-updating skills** that improve over time

---

## Setup and Configuration

### What do I need to install?

**Required:**
- [Claude Code](https://claude.ai/claude-code) - The Claude CLI
- Git - For version control
- jq - For JSON manipulation (`brew install jq`)

**Optional (based on tech stack):**
- Node.js + npm (for Node.js/TypeScript/React projects)
- Python + pip (for Python projects)
- Go (for Go projects)

See [Dependencies and Installation](#dependencies-and-installation) section for detailed setup instructions.

### How do I select my tech stack?

On first run of `./workflow.sh`, you'll be prompted to select:
1. Node.js/TypeScript
2. Python
3. React/Next.js
4. Go
5. Documentation
6. Research/Data Analysis
7. Other/Agnostic

Your selection configures quality checks automatically.

### Can I change my tech stack later?

Yes! Run `./workflow.sh` and choose option 3: "Change tech stack configuration".

Your quality checks will update to match the new stack.

### Where is my configuration stored?

- Tech stack and project name: `.template-config`
- Workflow phase: `.workflow-state`
- Quality checks: `prd.json` (after Phase 6 setup)

These files are git-ignored (user-specific).

---

## Workflow Questions

### Do I have to run all 6 phases?

**For new projects:** Yes, running all phases ensures thorough planning.

**For existing projects:** You can skip to Phase 6 if you already have a `prd.json`.

### Can I skip phases?

Yes, use option 2 in the workflow menu: "Skip to specific phase".

**Warning:** Skipping phases may result in missing prerequisites (interview notes, PRD, etc.).

### How long does the full workflow take?

Varies by project complexity:
- **Phase 1-2:** 30-60 minutes (discovery and PRD)
- **Phase 3-5:** 30-45 minutes (architecture, edge cases, validation)
- **Phase 6:** Hours to days (autonomous building)

You can pause and resume anytime.

### What if I want to start over?

```bash
# Reset workflow state
rm .workflow-state

# Remove tech stack config
rm .template-config

# Start fresh
./workflow.sh
```

---

## Ralph Loop (Phase 6)

### What is the Ralph Loop?

Ralph Loop is the autonomous build phase. It:
1. Reads `prd.json` for tasks
2. Implements one story at a time
3. Runs quality checks
4. Commits passing code
5. Repeats until all stories complete

### How do I control how many stories it builds?

```bash
# Build all stories, max 10 iterations
./ralph-loop.sh

# Build all stories, max 20 iterations
./ralph-loop.sh 20

# Build 3 stories, max 20 iterations
./ralph-loop.sh 20 3
```

### Why does it build one story at a time?

**Quality over speed:**
- Easier to debug individual stories
- Quality checks run after each story
- Git history stays clean
- Context doesn't degrade

### What happens if a quality check fails?

The loop will:
1. Try to fix the issue
2. Run checks again
3. Repeat until checks pass
4. Only then commit the code

**The loop never commits broken code.**

### Can I pause the Ralph Loop?

Yes! Press `Ctrl+C` to stop. Progress is saved in:
- `prd.json` (marks completed stories)
- `progress.txt` (learnings)
- Git commits (working code)

Resume by running `./ralph-loop.sh` again.

### How does memory work across iterations?

Each iteration has **fresh context**. Memory persists through:
- **Git commits** - Previous implementations
- **progress.txt** - Learnings and patterns
- **prd.json** - Completion status
- **AGENTS.md** - Directory-specific guidance

This prevents context degradation while maintaining continuity.

---

## Quality Checks

### What are quality checks?

Quality checks are commands that validate code before commits:
- **Type checking** (TypeScript, mypy, etc.)
- **Linting** (ESLint, pylint, etc.)
- **Testing** (Jest, pytest, etc.)

### How are quality checks configured?

**Automatically** based on your tech stack selection.

For example, Node.js projects get:
```json
{
  "qualityChecks": [
    "npm run typecheck",
    "npm run lint",
    "npm test"
  ]
}
```

### Can I customize quality checks?

Yes, edit `prd.json` directly:
```json
{
  "qualityChecks": [
    "npm run typecheck",
    "npm run custom-check"
  ]
}
```

### What if I don't have tests set up yet?

Start with minimal checks:
```json
{
  "qualityChecks": [
    "bash -c \"echo \\\"Tests TODO\\\"\""
  ]
}
```

Add real checks as your project matures.

---

## Skills and Learning

### What are skills?

Skills are reusable prompt templates in `skills/[skill-name]/SKILL.md` that guide Claude through specific tasks.

**Built-in skills:**
- **claudeception** - Extract learnings from sessions
- **agent-browser** - Browser automation
- **compound-engineering** - Multi-step workflows
- **interview** - Discovery questions
- **prd** - PRD generation
- **architecture** - Tech stack planning

### How do I use a skill?

```bash
# In Claude Code session:
claude code

# Reference the skill:
"Please follow the instructions in skills/claudeception/SKILL.md"
```

### What is the self-updating system?

The template learns and improves through:

1. **Capture** - Learnings saved to `progress.txt` after each story
2. **Review** - You approve/reject learnings:
   ```bash
   ./lib/review-learnings.sh
   ```
3. **Apply** - Approved learnings update skills:
   ```bash
   ./lib/apply-learnings.sh
   ```

This creates a compound learning effect.

---

## Dependencies and Installation

### Core Dependencies

#### Git
**Required by:** All phases

**Installation:**
- macOS: `xcode-select --install`
- Linux: `sudo apt-get install git`
- Windows: Download from [git-scm.com](https://git-scm.com/downloads)

**Verification:**
```bash
git --version
```

#### jq (JSON processor)
**Required by:** Phase 6 (Build), Ralph loop

**Installation:**
- macOS: `brew install jq`
- Linux: `sudo apt-get install jq`
- Windows: Download from [stedolan.github.io/jq](https://stedolan.github.io/jq/)

**Verification:**
```bash
jq --version
```

#### Claude Code CLI
**Required by:** All phases that interact with AI

**Installation:**
Follow the guide at [github.com/anthropics/claude-code](https://github.com/anthropics/claude-code)

**Verification:**
```bash
claude --version
```

### Tech Stack Dependencies

#### Node.js/TypeScript/React
**Installation:** Download from [nodejs.org](https://nodejs.org/)

**Verification:**
```bash
node --version
npm --version
```

#### Python
**Installation:** Download from [python.org](https://www.python.org/downloads/)

**Verification:**
```bash
python3 --version
pip3 --version
```

#### Go
**Installation:** Download from [go.dev](https://go.dev/doc/install)

**Verification:**
```bash
go version
```

---

## Working Offline

### Can I use this template offline?

**Yes!** The template is designed to work offline after initial setup.

**What works offline:**
- ✅ All 6 workflow phases
- ✅ Ralph autonomous build loop (requires Claude API)
- ✅ Quality checks (if tools installed)
- ✅ Git operations
- ✅ All skills (after initial fetch)

**What requires network:**
- Initial skill downloads
- Claude API for autonomous building
- Fetching React best practices (one-time)

### How do I prepare for offline work?

Run these commands while online:

```bash
# Complete initial setup
./one-time-setup.sh

# Install project dependencies
npm install  # or pip install, etc.
```

This downloads and caches all external resources.

---

## Git Workflow

### Initial Setup

Configure Git (first time only):

```bash
# Set your name and email
git config --global user.name "Your Name"
git config --global user.email "your.email@example.com"

# Set default branch name
git config --global init.defaultBranch main
```

### Basic Workflow

```bash
# Check status
git status

# See changes
git diff

# Stage files
git add filename.txt

# Commit changes
git commit -m "feat: Add feature"

# View history
git log --oneline
```

### Branching

```bash
# Create and switch to new branch
git checkout -b feature/user-auth

# Switch between branches
git checkout main

# Merge branch
git checkout main
git merge feature/user-auth

# Delete branch
git branch -d feature/user-auth
```

### Commit Message Format

```
<type>: <subject>

<body>

<footer>
```

**Types:**
- **feat**: New feature
- **fix**: Bug fix
- **docs**: Documentation
- **style**: Code style
- **refactor**: Code refactoring
- **test**: Tests
- **chore**: Build/tooling

---

## Troubleshooting

### The workflow won't start

**Check prerequisites:**
```bash
git --version
jq --version
claude --version
```

**Make scripts executable:**
```bash
chmod +x workflow.sh
```

### Quality checks fail but code looks correct

**Check if tools are installed:**
```bash
which tsc
which eslint
which jest
```

**Verify quality checks match package.json:**
```bash
jq '.qualityChecks' prd.json
cat package.json | grep scripts -A 10
```

### "prd.json not found" error

You need to complete Phases 1-5 first, or create `prd.json` manually.

### Git commits aren't happening

**Likely causes:**
1. Quality checks failing - Fix the checks first
2. Git not initialized:
   ```bash
   git init
   git add .
   git commit -m "Initial commit"
   ```

---

## Advanced Usage

### Can I use this for non-code projects?

**Yes!** Select tech stack option 5 (Documentation) or 6 (Research/Data Analysis) during setup.

Perfect for:
- Documentation projects: User guides, API docs, wikis
- Research projects: Data analysis, academic research
- Content creation: Blog series, ebooks, courses

See [NON-CODE-PROJECTS.md](NON-CODE-PROJECTS.md) for comprehensive guide.

### Can I run multiple projects simultaneously?

**Yes**, in separate directories:
```bash
cd ~/project1
./workflow.sh

cd ~/project2
./workflow.sh
```

---

## Getting Help

- **Documentation:** Read [GUIDE.md](../GUIDE.md) for detailed guides
- **Examples:** Check `skills/` directory for concrete examples
- **Issues:** File bugs or questions at the repository

Still have questions? Open an issue on GitHub!
