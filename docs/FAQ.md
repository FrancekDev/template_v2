# Frequently Asked Questions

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

## Ralph Loop (Phase 6)

### What is the Ralph Loop?

Ralph Loop is the autonomous build phase. It:
1. Reads `prd.json` for tasks
2. Implements one story at a time
3. Runs quality checks
4. Commits passing code
5. Repeats until all stories complete

### Why does Ralph loop use --dangerously-skip-permissions?

Ralph Loop is designed for **fully autonomous operation** without manual intervention. To achieve this, it uses the `--dangerously-skip-permissions` CLI flag.

**Why this is necessary:**
- Each iteration spawns a fresh Claude Code process
- Operations like file edits, git commits, and quality checks normally require permission approval
- Manual permission prompts would break the autonomous workflow
- The loop could run overnight or unattended, but only if permissions are pre-approved

**How it works:**
The flag is added in ralph-loop.sh line 306:
```bash
claude --dangerously-skip-permissions "$iteration_prompt" 2>&1 | tee "$output_file"
```

This tells Claude Code to execute all operations without prompting for approval, enabling true autonomous building.

**Why you should trust this:**
- Git provides a complete audit trail of every change
- Each story is a separate commit, easy to review or rollback
- Quality checks validate code before any commit happens
- All operations are scoped to your project directory
- You're running code generation you initiated, not untrusted code

See RALPH.md "Autonomous Operation & Permissions" section for full details.

### Is it safe to skip permission checks in Ralph loop?

**Yes, for local git-tracked development.** Here's why:

**Safety mechanisms in place:**

1. **Git tracking**
   - Every change is committed with descriptive messages
   - Full audit trail: `git log` shows exactly what was done
   - Easy rollback: `git reset --hard HEAD~1` to undo any story
   - Per-story commits give granular control

2. **Quality checks**
   - Code must pass typecheck, lint, and tests before commit
   - Broken code never gets committed
   - Validates correctness before making it permanent

3. **Scoped operations**
   - All work happens in your project directory
   - No system-wide changes (no sudo operations)
   - No modification of files outside project

4. **Local development context**
   - You're running your own code, not untrusted third-party code
   - You control the PRD that defines what gets built
   - You review commits after each session

**When NOT to skip permissions:**

❌ **CI/CD pipelines** - Use restrictive permissions
❌ **Running untrusted code** - Always review first
❌ **Production deployments** - Require explicit approvals
❌ **Shared development environments** - Could affect others

**Think of it like this:**
Ralph Loop has the same permissions you'd have coding manually. The difference is:
- You don't have to approve every individual file edit
- Git commits provide the review checkpoint instead
- You can rollback anything unwanted

**Example rollback:**
```bash
# See what the last 3 stories did
git log -3 --oneline

# Don't like the last story?
git reset --hard HEAD~1

# Want to undo last 3 stories?
git reset --hard HEAD~3
```

Every change is reversible. That's the safety net.

**For more details**, see RALPH.md "Autonomous Operation & Permissions" section.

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

Yes, three ways:

**1. Edit prd.json directly:**
```json
{
  "qualityChecks": [
    "npm run typecheck",
    "npm run custom-check"
  ]
}
```

**2. Update for tech stack:**
Edit `lib/update-quality-checks.sh` to change defaults for a stack.

**3. Add to package.json:**
```json
{
  "scripts": {
    "custom-check": "your-command-here"
  }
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

### My quality check keeps failing. What do I do?

1. **Run the check manually** to see the error:
   ```bash
   npm run typecheck
   ```

2. **Fix the underlying issue** (type errors, lint warnings, etc.)

3. **Verify the fix:**
   ```bash
   npm run typecheck && echo "Fixed!"
   ```

4. **Resume the loop:**
   ```bash
   ./ralph-loop.sh
   ```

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

### How do I add custom skills?

See [CONTRIBUTING.md](../CONTRIBUTING.md) - Section "Adding New Skills".

## Troubleshooting

### The workflow won't start

**Check prerequisites:**
```bash
# Git installed?
git --version

# jq installed?
jq --version

# Claude Code installed?
claude --version
```

**Check files:**
```bash
# One-time setup run?
ls -la one-time-setup.sh

# Is it executable?
chmod +x workflow.sh
```

### Claude Code isn't responding

**Try:**
1. Restart Claude Code: `^C` and run command again
2. Check internet connection
3. Verify Claude Code subscription is active

### Quality checks fail but code looks correct

**Common issues:**

**1. Tools not installed:**
```bash
# Check if tools exist
which tsc
which eslint
which jest
```

**2. Wrong commands in prd.json:**
```bash
# Verify quality checks match your package.json scripts
jq '.qualityChecks' prd.json
cat package.json | grep scripts -A 10
```

**3. Config files missing:**
```bash
# TypeScript
ls tsconfig.json

# ESLint
ls .eslintrc*

# Testing
ls jest.config.js
```

### "prd.json not found" error

**You need to complete Phases 1-5 first**, or create `prd.json` manually.

**Quick fix for existing projects:**
```json
{
  "project": "My Project",
  "qualityChecks": ["echo \"OK\""],
  "userStories": [
    {
      "id": "US-001",
      "title": "First story",
      "description": "Description here",
      "priority": "high",
      "passes": false,
      "acceptanceCriteria": ["Criterion 1"]
    }
  ]
}
```

### Ralph Loop completes but stories aren't done

**Check `prd.json`:**
```bash
# See which stories passed
jq '.userStories[] | select(.passes == true) | .id' prd.json

# See which stories failed
jq '.userStories[] | select(.passes == false) | .id' prd.json
```

**Check `progress.txt`** for errors or blockers mentioned.

### Git commits aren't happening

**Likely causes:**

1. **Quality checks failing** - Fix the checks first
2. **Git not initialized:**
   ```bash
   git init
   git add .
   git commit -m "Initial commit"
   ```
3. **No changes to commit** - Loop might think story is already done

### I'm getting "Bash 3.2" compatibility errors

This template is designed for **macOS Bash 3.2** (the default).

**If using Linux/newer Bash:** Scripts should still work, but if you encounter issues, check for:
- Associative arrays (we avoid these)
- Modern Bash features (we use POSIX-compatible syntax)

Report issues at the repository!

## Offline and Network Issues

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

**See [OFFLINE-WORK.md](OFFLINE-WORK.md) for complete offline guide.**

### How do I prepare for offline work?

Run these commands while online:

```bash
# Complete initial setup
./one-time-setup.sh

# Fetch React best practices (creates cache)
./lib/fetch-react-best-practices.sh

# Install project dependencies
npm install  # or pip install, etc.
```

This downloads and caches all external resources.

### What if skill fetching fails?

The fetch scripts automatically:
1. **Retry 3 times** with 2-second delays
2. **Fall back to cache** if available
3. **Prompt for action** if all else fails

When prompted, you can:
- Retry fetching
- Provide local path to files
- Skip the resource
- Abort

### Where are external resources cached?

All external resources are cached in `.skill-cache/`:

```bash
# View cached resources
ls -la .skill-cache/

# Clear and re-download
rm -rf .skill-cache/
./lib/fetch-skill.sh ...
```

This directory is gitignored and safe to delete/refresh.

### Can I work offline with Claude Code?

The workflow phases work offline, but **Ralph Loop requires Claude API** access.

**Alternatives when offline:**
- Run phases manually: `./phases/1-discover.sh`
- Use cached skills and documentation
- Resume Ralph Loop when online

### How do I handle "network unavailable" errors?

**For skill fetching:**
```bash
# Use the resilient fetch script
./lib/fetch-skill.sh github <repo-url> <skill-name>

# Or provide local path when prompted
```

**For React best practices:**
```bash
# Run the fetch script
./lib/fetch-react-best-practices.sh

# Automatically uses cache if offline
```

Scripts will fall back to cached versions automatically.

## Advanced Usage

### Can I use this for non-code projects?

**Yes!** This template works great for non-code projects.

Select tech stack option 5 (Documentation) or 6 (Research/Data Analysis) during setup.

Perfect for:
- **Documentation projects**: User guides, API docs, wikis, tutorials
- **Research projects**: Data analysis, academic research, market research
- **Content creation**: Blog series, ebooks, course materials, technical writing

These tech stacks have minimal or no quality checks, since the outputs are documents and reports rather than code.

**See [NON-CODE-PROJECTS.md](NON-CODE-PROJECTS.md) for comprehensive guide with examples.**

### Can I run multiple projects simultaneously?

**Yes**, but in separate directories:
```bash
# Project 1
cd ~/project1
./workflow.sh

# Project 2
cd ~/project2
./workflow.sh
```

Each has independent state (`.workflow-state`, `.template-config`, `prd.json`).

### Can I integrate this with CI/CD?

**Yes!** Use the same quality checks:

```yaml
# .github/workflows/ci.yml
- name: Run quality checks
  run: |
    jq -r '.qualityChecks[]' prd.json | while read cmd; do
      eval "$cmd"
    done
```

See [docs/QUALITY-CHECKS.md](QUALITY-CHECKS.md) for more on CI/CD integration.

### How do I contribute improvements back?

See [CONTRIBUTING.md](../CONTRIBUTING.md) for the full guide!

**Quick version:**
1. Fork the repo
2. Make your changes
3. Test thoroughly
4. Submit a pull request

## Getting Help

- **Documentation:** Read [WORKFLOW.md](../WORKFLOW.md) for detailed guides
- **Examples:** Check `skills/` directory for concrete examples
- **Issues:** File bugs or questions at the repository
- **Community:** (Link to Discord/discussions if available)

Still have questions? Open an issue on GitHub!
