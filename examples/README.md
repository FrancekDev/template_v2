# Ralph Loop Examples

This directory contains example `prd.json` files demonstrating how to structure projects for the Ralph autonomous build loop.

## Available Examples

### prd-task-manager.json

A complete example for building a **Task Manager CLI application** using Node.js and TypeScript.

**Features demonstrated:**
- ✓ Proper story prioritization (high → medium → low)
- ✓ Dependency management between stories
- ✓ Specific, testable acceptance criteria
- ✓ Quality check configuration for Node.js/TypeScript
- ✓ Story categories for organization
- ✓ Complexity indicators (simple, medium)
- ✓ Progressive feature implementation

**Project structure:**
- US-001: Setup (foundation)
- US-002-003: Core models and storage
- US-004: CLI framework
- US-005-008: Core commands (add, list, complete, delete)
- US-009: Persistence
- US-010-011: Advanced features (update, search)
- US-012: Documentation

**Expected execution time:** 8-12 Ralph iterations

**How to use:**
```bash
# Copy to your project root
cp examples/prd-task-manager.json prd.json

# Configure quality checks for Node.js
./lib/update-quality-checks.sh

# Start the build loop
./ralph-loop.sh 15
```

## Creating Your Own prd.json

### Required Structure

```json
{
  "project": "Your Project Name",
  "version": "1.0",
  "description": "Optional project description",
  "qualityChecks": [
    "command 1",
    "command 2",
    "command 3"
  ],
  "userStories": [
    {
      "id": "US-001",
      "title": "Story Title",
      "description": "What needs to be done and why",
      "priority": "high",
      "complexity": "simple",
      "passes": false,
      "acceptanceCriteria": [
        "Specific criterion 1",
        "Specific criterion 2"
      ],
      "dependencies": [],
      "category": "setup"
    }
  ]
}
```

### Field Descriptions

**Project-level fields:**
- `project` (required): Project name
- `version` (required): Version number
- `description` (optional): Project description
- `qualityChecks` (required): Array of shell commands to run before each commit

**User story fields:**
- `id` (required): Unique identifier (e.g., "US-001")
- `title` (required): Brief story title
- `description` (required): Detailed explanation of what and why
- `priority` (required): "high", "medium", or "low"
- `complexity` (required): "simple", "medium", or "complex"
- `passes` (required): Boolean, false = todo, true = completed
- `acceptanceCriteria` (required): Array of specific, testable requirements
- `dependencies` (required): Array of story IDs that must complete first
- `category` (optional): Organizational category (e.g., "setup", "core", "feature")

### Best Practices

#### 1. Story Size
**Good:** Completable in one iteration (< 30 minutes)
```json
{
  "id": "US-005",
  "title": "Implement 'add' Command",
  "description": "Create the 'task add' command to add new tasks.",
  "acceptanceCriteria": [
    "Command accepts title and optional description",
    "Creates task with TODO status",
    "Displays confirmation message",
    "Error handling for missing title"
  ]
}
```

**Bad:** Too large for one iteration
```json
{
  "id": "US-BAD",
  "title": "Build Complete Task Manager",
  "description": "Implement all task management features.",
  "acceptanceCriteria": [
    "CRUD operations",
    "CLI interface",
    "Persistence",
    "Search and filtering",
    "Documentation"
  ]
}
```

#### 2. Acceptance Criteria
**Good:** Specific and testable
```json
"acceptanceCriteria": [
  "Task interface defined with id, title, description, status, createdAt",
  "TaskStatus enum defined with values: TODO, IN_PROGRESS, DONE",
  "Unit tests in tests/types/Task.test.ts covering all validation scenarios",
  "All tests pass"
]
```

**Bad:** Vague and untestable
```json
"acceptanceCriteria": [
  "Create task model",
  "Make it work well",
  "Add some tests"
]
```

#### 3. Dependencies
**Good:** Clear dependency chain
```json
[
  {
    "id": "US-001",
    "title": "Setup Project",
    "dependencies": []
  },
  {
    "id": "US-002",
    "title": "Create Models",
    "dependencies": ["US-001"]
  },
  {
    "id": "US-003",
    "title": "Add CLI",
    "dependencies": ["US-002"]
  }
]
```

**Bad:** Circular dependencies
```json
[
  {
    "id": "US-001",
    "dependencies": ["US-002"]  // ✗ US-001 depends on US-002
  },
  {
    "id": "US-002",
    "dependencies": ["US-001"]  // ✗ US-002 depends on US-001
  }
]
```

#### 4. Priorities
**Good:** Distributed priorities
```json
[
  {"id": "US-001", "priority": "high"},    // Foundation
  {"id": "US-002", "priority": "high"},    // Core feature
  {"id": "US-003", "priority": "medium"},  // Important feature
  {"id": "US-004", "priority": "medium"},  // Nice to have
  {"id": "US-005", "priority": "low"}      // Enhancement
]
```

**Bad:** Everything is high priority
```json
[
  {"id": "US-001", "priority": "high"},
  {"id": "US-002", "priority": "high"},
  {"id": "US-003", "priority": "high"},
  {"id": "US-004", "priority": "high"},
  {"id": "US-005", "priority": "high"}  // If everything is high, nothing is!
]
```

#### 5. Quality Checks
**Good:** Tech stack appropriate
```json
// Node.js/TypeScript
"qualityChecks": [
  "npm run typecheck",
  "npm run lint",
  "npm test"
]

// Python
"qualityChecks": [
  "python -m mypy .",
  "python -m pylint src",
  "python -m pytest"
]

// Go
"qualityChecks": [
  "go vet ./...",
  "go test ./..."
]
```

**Bad:** Missing or inappropriate checks
```json
// ✗ No checks (anything commits)
"qualityChecks": []

// ✗ Wrong tech stack (Python project with npm commands)
"qualityChecks": [
  "npm run test"
]
```

## Converting PRD Markdown to JSON

If you have a PRD in Markdown format (tasks/prd.md), use Claude Code to convert it:

```bash
# Ask Claude Code:
"Please convert tasks/prd.md to prd.json format. Extract all user stories
with their IDs, titles, priorities, acceptance criteria, and set passes: false
for all. Save to prd.json"
```

Or run Phase 6 which guides you through this process:
```bash
./phases/6-build.sh
```

## Validating Your prd.json

**Check JSON syntax:**
```bash
jq empty prd.json && echo "✓ Valid JSON" || echo "✗ Invalid JSON"
```

**View story summary:**
```bash
jq -r '.userStories[] | "[\(.id)] \(.title) - Priority: \(.priority), Passes: \(.passes)"' prd.json
```

**Check dependencies:**
```bash
# List all dependencies
jq -r '.userStories[] | select(.dependencies | length > 0) | "\(.id) depends on: \(.dependencies | join(", "))"' prd.json
```

**Verify quality checks:**
```bash
jq -r '.qualityChecks[]' prd.json
```

## Example Session

```bash
# 1. Copy example to project root
cp examples/prd-task-manager.json prd.json

# 2. Review the stories
jq '.userStories[] | {id, title, priority}' prd.json

# 3. Configure quality checks for your tech stack
./lib/update-quality-checks.sh

# 4. Start Ralph loop (limit to 1 story for testing)
./ralph-loop.sh 10 1

# 5. Check progress
git log --oneline -1
jq '.userStories[] | select(.passes == true) | .id' prd.json

# 6. Review learnings
tail -50 progress.txt

# 7. Continue for more stories
./ralph-loop.sh 15 5  # Complete 5 more stories
```

## Tips

**Start small:**
- Use `./ralph-loop.sh 10 1` to complete one story first
- Verify it works as expected
- Then run for more stories

**Monitor progress:**
```bash
# Count completed stories
jq '[.userStories[] | select(.passes == true)] | length' prd.json

# List incomplete stories
jq '.userStories[] | select(.passes == false) | .id' prd.json
```

**Adjust on the fly:**
- Edit prd.json to change priorities, add stories, clarify acceptance criteria
- Ralph picks up changes in next iteration
- No need to restart the loop

**Quality over speed:**
- Don't rush by removing quality checks
- Let the agent fix issues properly
- Better to complete 3 stories correctly than 10 with bugs

## Troubleshooting

**"Max iterations reached"**
- Stories too complex → break them down
- Quality checks failing → review failure output
- Increase iterations: `./ralph-loop.sh 20`

**"Wrong story being implemented"**
- Check priorities in prd.json
- Verify dependencies are correct
- Agent picks highest priority with met dependencies

**Quality checks always failing**
- Verify checks match your tech stack: `./lib/update-quality-checks.sh`
- Manually run checks to see errors: `npm run typecheck && npm run lint && npm test`
- Fix configuration issues before running Ralph

## More Examples

Want more examples? Submit a PR or open an issue:
- Web application (React + Express)
- Python data analysis pipeline
- Documentation project
- Go microservice
- Shell script tool

## Resources

- [RALPH.md](../RALPH.md) - Complete Ralph loop documentation
- [CLAUDE.md](../CLAUDE.md) - Agent instructions
- [WORKFLOW.md](../WORKFLOW.md) - Full workflow guide
- [docs/QUALITY-CHECKS.md](../docs/QUALITY-CHECKS.md) - Quality check configuration
