# Contributing to Claude Build Workflow

Thank you for your interest in improving this template! This guide explains how to customize and extend the workflow for your needs.

## Table of Contents

- [Adding New Skills](#adding-new-skills)
- [Customizing Phases](#customizing-phases)
- [Modifying Quality Checks](#modifying-quality-checks)
- [Extending the Workflow](#extending-the-workflow)
- [Contributing Back](#contributing-back)

## Adding New Skills

Skills are reusable prompt templates that guide Claude through specific tasks. Each skill lives in `skills/[skill-name]/SKILL.md`.

### Skill Structure

```
skills/
└── your-skill-name/
    └── SKILL.md
```

### Creating a Skill

1. **Create the directory**:
```bash
mkdir -p skills/your-skill-name
```

2. **Create SKILL.md** with this structure:
```markdown
# [Skill Name]

## What This Skill Does

Brief description of the skill's purpose and when to use it.

## When to Use This Skill

- Scenario 1
- Scenario 2
- Scenario 3

## How to Use

### Option 1: Via Workflow Phase
[Instructions for integrated usage]

### Option 2: Standalone
[Instructions for standalone usage]

## Instructions for Claude

[Detailed, step-by-step instructions for Claude to follow]

## Examples

### Example 1: [Scenario]
[Concrete example with input/output]

## Best Practices

- Best practice 1
- Best practice 2

## Common Pitfalls

- Pitfall 1 and how to avoid it
- Pitfall 2 and how to avoid it
```

3. **Document in WORKFLOW.md**: Add a section explaining the skill

4. **Test the skill**:
```bash
# Start Claude Code and reference your skill
claude code

# In the session, say:
# "Please follow the instructions in skills/your-skill-name/SKILL.md"
```

### Examples of Existing Skills

- **skills/claudeception/** - Extracts learnings from sessions
- **skills/agent-browser/** - Browser automation
- **skills/compound-engineering/** - Multi-step engineering workflows

Study these for reference!

## Customizing Phases

Each phase has a script in `phases/[N]-[name].sh` that:
1. Checks prerequisites
2. Prepares prompts for Claude
3. Guides user through the phase
4. Validates outputs

### Modifying a Phase

1. **Edit the phase script**:
```bash
# Example: Modify the discovery interview
vim phases/1-discover.sh
```

2. **Update the skill** (if applicable):
```bash
vim skills/interview/SKILL.md
```

3. **Test the phase**:
```bash
# Set workflow to this phase
echo "1" > .workflow-state

# Run workflow
./workflow.sh
```

### Adding a New Phase

1. **Create phase script**:
```bash
# Create phases/7-new-phase.sh
cp phases/6-build.sh phases/7-new-phase.sh
# Edit to implement your phase logic
```

2. **Update workflow.sh**:
   - Add phase to `get_phase_name()` function
   - Add output file to `get_phase_file()` function
   - Add phase execution in `run_phase()` case statement

3. **Create corresponding skill**:
```bash
mkdir -p skills/new-phase
vim skills/new-phase/SKILL.md
```

4. **Update documentation**:
   - Add phase to README.md
   - Add phase to WORKFLOW.md
   - Update workflow overview

## Modifying Quality Checks

Quality checks ensure code quality before commits. They're automatically configured based on tech stack.

### Default Quality Checks

See `workflow.sh` function `get_quality_checks()` for tech stack mappings.

### Adding Custom Checks for a Tech Stack

1. **Edit workflow.sh**:
```bash
vim workflow.sh
```

2. **Update the tech stack case** in `get_quality_checks()`:
```bash
nodejs)
    echo '["npm run typecheck", "npm run lint", "npm test", "npm run custom"]'
    ;;
```

3. **Update the helper script**:
```bash
vim lib/update-quality-checks.sh
```

4. **Mirror the change** in the corresponding case statement

5. **Document in docs/QUALITY-CHECKS.md**

### Project-Specific Quality Checks

For one-off custom checks:

1. **Edit prd.json directly**:
```json
{
  "qualityChecks": [
    "npm run typecheck",
    "npm run lint",
    "npm test",
    "./custom-check.sh"
  ]
}
```

2. **Or run**:
```bash
./lib/update-quality-checks.sh
# Then manually edit prd.json
```

## Extending the Workflow

### Adding a New Tech Stack

1. **Update workflow.sh**:
```bash
# Add to select_tech_stack() menu
echo "  8. Ruby"

# Add case in select_tech_stack()
8) tech_stack="ruby" ;;

# Add case in get_quality_checks()
ruby)
    echo '["bundle exec rubocop", "bundle exec rspec"]'
    ;;

# Add quality check display
ruby)
    echo "Recommended quality checks:"
    echo "  • bundle exec rubocop  (Linting)"
    echo "  • bundle exec rspec    (Testing)"
    ;;
```

2. **Update lib/update-quality-checks.sh**:
```bash
# Add case in get_quality_checks()
ruby)
    echo '["bundle exec rubocop", "bundle exec rspec"]'
    ;;
```

3. **Document in docs/QUALITY-CHECKS.md**:
```markdown
### Ruby
\`\`\`json
"qualityChecks": [
  "bundle exec rubocop",
  "bundle exec rspec"
]
\`\`\`

**Requirements:**
- RuboCop installed for linting
- RSpec installed for testing
```

### Adding Helper Scripts

Helper scripts in `lib/` automate common tasks.

1. **Create the script**:
```bash
vim lib/your-helper.sh
```

2. **Follow bash best practices**:
```bash
#!/bin/bash
set -e  # Exit on error

# Use color codes for output
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

# Clear error messages
# Validate prerequisites
# Create backups before modifications
```

3. **Make executable**:
```bash
chmod +x lib/your-helper.sh
```

4. **Test**:
```bash
./lib/your-helper.sh
```

5. **Document** in relevant .md files

## Contributing Back

If you've made improvements you'd like to share:

### 1. Fork and Branch

```bash
git checkout -b feature/your-improvement
```

### 2. Make Your Changes

- Follow existing code style
- Update documentation
- Test thoroughly

### 3. Document Your Changes

- Update README.md if adding features
- Update WORKFLOW.md for process changes
- Add to docs/FAQ.md if relevant
- Update this CONTRIBUTING.md if changing contribution process

### 4. Commit with Clear Messages

```bash
git commit -m "feat: Add Ruby tech stack support

- Added Ruby to tech stack selection
- Configured RuboCop and RSpec quality checks
- Updated documentation

Tests: passing"
```

### 5. Submit Pull Request

Include:
- Clear description of the change
- Why it's useful
- How to test it
- Screenshots/examples if applicable

## Code Style Guidelines

### Bash Scripts

- Use `set -e` to fail fast
- Quote variables: `"$variable"`
- Use `local` for function variables
- Bash 3.2 compatible (macOS default)
- Color-coded output (BLUE/GREEN/YELLOW/RED)
- Clear error messages with actionable guidance

### Markdown Documentation

- Use headings hierarchically (H1 → H2 → H3)
- Include code examples
- Provide concrete use cases
- Keep language clear and concise
- Use lists for scannable content

### JSON Files

- Use 2-space indentation
- Validate with `jq`
- Include comments in documentation, not in JSON

## Testing Your Changes

### Test Full Workflow

```bash
# Reset workflow
rm -f .workflow-state .template-config

# Run from start
./workflow.sh
```

### Test Specific Phase

```bash
# Set phase
echo "3" > .workflow-state

# Run
./workflow.sh
```

### Test Ralph Loop

```bash
# Ensure prd.json exists with test stories
./ralph-loop.sh 5 1  # 1 story, max 5 iterations
```

### Test Helper Scripts

```bash
# Test each script standalone
./lib/capture-learning.sh
./lib/review-learnings.sh
./lib/apply-learnings.sh
./lib/update-quality-checks.sh
```

## Questions?

- Check [FAQ.md](docs/FAQ.md) for common questions
- Review existing skills in `skills/` for examples
- Read [WORKFLOW.md](WORKFLOW.md) for detailed process documentation

Thank you for contributing! 🎉
