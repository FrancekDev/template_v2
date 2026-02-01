# Quality Checks Configuration

Quality checks are automatically configured based on your selected tech stack. This ensures that your project uses appropriate linting, type checking, and testing tools.

## How It Works

1. **During Workflow Setup**: You select a tech stack (Node.js, Python, React, etc.) in `./workflow.sh`
2. **Tech Stack Stored**: Your selection is saved in `.template-config`
3. **Phase 6 (Build)**: When converting PRD to prd.json, you're offered to configure quality checks
4. **Automatic Configuration**: Quality checks in `prd.json` are set based on your tech stack

## Supported Tech Stacks

### Node.js/TypeScript
```json
"qualityChecks": [
  "npm run typecheck",
  "npm run lint",
  "npm test"
]
```

**Requirements:**
- `package.json` with scripts for `typecheck`, `lint`, and `test`
- TypeScript configured (tsconfig.json)
- ESLint configured (.eslintrc)
- Test framework (Jest, Vitest, etc.)

### Python
```json
"qualityChecks": [
  "python -m mypy .",
  "python -m pylint .",
  "pytest"
]
```

**Requirements:**
- mypy installed for type checking
- pylint installed for linting
- pytest installed for testing

### React/Next.js
```json
"qualityChecks": [
  "npm run typecheck",
  "npm run lint",
  "npm test"
]
```

**Requirements:**
- Same as Node.js/TypeScript
- ESLint with React rules

### Go
```json
"qualityChecks": [
  "go vet ./...",
  "go test ./..."
]
```

**Requirements:**
- Go installed
- Project uses Go modules

### Documentation Projects
```json
"qualityChecks": [
  "bash -c \"[ -f README.md ] && echo \\\"README exists\\\" || exit 1\""
]
```

**Requirements:**
- README.md file exists

### Research/Data Projects
```json
"qualityChecks": [
  "bash -c \"echo \\\"No quality checks for research projects\\\"\""
]
```

No requirements - minimal checks for exploratory work.

### Agnostic/Other
```json
"qualityChecks": [
  "bash -c \"echo \\\"No quality checks configured\\\"\""
]
```

No requirements - configure manually in prd.json as needed.

## Manual Configuration

### Update Quality Checks
After changing your tech stack or to force a refresh:

```bash
./lib/update-quality-checks.sh
```

This will:
- Read your tech stack from `.template-config`
- Update `prd.json` quality checks
- Create a backup before modifying

### Custom Quality Checks
To add custom checks, edit `prd.json` manually:

```json
{
  "qualityChecks": [
    "npm run typecheck",
    "npm run lint",
    "npm test",
    "npm run custom-check"  // Your custom check
  ]
}
```

Or modify `lib/update-quality-checks.sh` to add permanent custom checks for your tech stack.

## PRD Validation

Before the build phase starts, the system automatically validates your `prd.json` file to catch structural issues early.

### What Gets Validated

1. **JSON Syntax**: Ensures prd.json is valid JSON
2. **Required Root Fields**: Checks for `project`, `version`, `qualityChecks`, `userStories`
3. **Quality Checks**: Validates qualityChecks is an array with non-empty strings
4. **User Story Structure**: Each story must have required fields:
   - `id`, `title`, `description`
   - `priority` (high/medium/low), `complexity` (simple/medium/complex)
   - `passes` (boolean), `acceptanceCriteria` (array), `dependencies` (array), `category`
5. **Dependency References**: All dependency IDs must reference existing stories
6. **Circular Dependencies**: Detects and reports dependency cycles
7. **Unique Story IDs**: No duplicate story IDs allowed

### Running Validation Manually

To validate your prd.json at any time:

```bash
./lib/validate-prd.sh
# or specify a different file:
./lib/validate-prd.sh path/to/custom-prd.json
```

**Successful validation:**
```
✓ Valid JSON syntax
✓ PRD validation passed! No issues found.
```

**Validation errors:**
```
✗ PRD validation failed with 3 error(s):
✗ Missing required root field: 'version'
✗ Story US-001: Invalid priority 'super-high' (must be: high, medium, or low)
✗ Story US-002: Invalid dependency reference 'US-999' (story does not exist)
```

### Automatic Validation

PRD validation runs automatically:
- **Before build phase**: Ralph loop validates prd.json on startup
- **Build fails immediately**: If validation fails, build does not start
- **Clear error messages**: Shows exactly what needs to be fixed

This prevents:
- Cryptic jq parsing errors during the build
- Invalid dependencies breaking story selection
- Malformed stories causing build failures mid-process

### Fixing Validation Errors

**Invalid JSON Syntax:**
```bash
# See detailed syntax errors:
jq . prd.json
```

**Missing Required Fields:**
Add missing fields to your prd.json. Example:
```json
{
  "project": "My Project",
  "version": "1.0",
  "qualityChecks": ["npm test"],
  "userStories": [...]
}
```

**Circular Dependencies:**
Review your dependency structure. Example of circular dependency:
```
US-001 depends on US-002
US-002 depends on US-003
US-003 depends on US-001  ← Creates a cycle!
```

Fix by removing one dependency or restructuring stories.

**Invalid Story Structure:**
Ensure each story has all required fields with correct types:
```json
{
  "id": "US-001",
  "title": "Story title",
  "description": "Story description",
  "priority": "high",
  "complexity": "medium",
  "passes": false,
  "acceptanceCriteria": ["Criterion 1", "Criterion 2"],
  "dependencies": [],
  "category": "feature"
}
```

## Build Phase Behavior

During Phase 6 (Ralph autonomous build loop):

1. **PRD Validation**: Validates prd.json structure before starting
2. **Before Each Commit**: ALL quality checks run
3. **If Any Check Fails**: Code is NOT committed
4. **Agent Iterates**: Fixes issues until checks pass
5. **Only Then**: Commits the working code

This ensures:
- Valid PRD structure before build begins
- No broken code in your git history
- Quality standards maintained automatically
- Type safety, code style, and tests enforced

### Quality Check Failure Handling

The build loop intelligently handles quality check failures:

1. **Detection**: Automatically detects when quality checks fail (vs other types of failures)
2. **Error Display**: Shows full error output to help debug the issue
3. **Retry Threshold**: After 3 consecutive quality check failures, prompts for action
4. **User Options**:
   - **Retry**: Try the story again (resets failure counter)
   - **Skip story**: Move to next story, leaving current one incomplete
   - **Skip checks**: Temporarily disable quality checks (NOT RECOMMENDED)
   - **Abort**: Stop the build loop entirely

**Example failure prompt:**
```
⚠ Story US-025: Quality checks have failed 3 consecutive times.

What would you like to do?
  (r) Retry - Try the story again
  (s) Skip story - Mark as incomplete and move to next story
  (c) Skip checks - Continue without quality checks (not recommended)
  (a) Abort - Stop the loop

Choice [r/s/c/a]:
```

### Running Individual Quality Checks

To debug a failing check, you can run them individually:

**Node.js/TypeScript:**
```bash
npm run typecheck  # Type checking only
npm run lint       # Linting only
npm test           # Tests only
```

**Python:**
```bash
python -m mypy .      # Type checking only
python -m pylint .    # Linting only
pytest                # Tests only
pytest tests/test_specific.py  # Specific test file
```

**Go:**
```bash
go vet ./...      # Vetting only
go test ./...     # Tests only
go test -v ./pkg/specific  # Specific package with verbose output
```

This allows you to:
- Focus on one type of issue at a time
- Get faster feedback during debugging
- Understand which specific check is failing

## Troubleshooting

### Common Quality Check Issues

#### TypeScript Errors

**"npm run typecheck: command not found"**

Add to your `package.json`:
```json
{
  "scripts": {
    "typecheck": "tsc --noEmit"
  }
}
```

**"Cannot find module" errors**

Install missing dependencies:
```bash
npm install @types/node @types/react  # or whatever types are missing
```

**"Argument of type X is not assignable to parameter of type Y"**

Fix type mismatches in your code or update type definitions.

#### Linting Errors

**"npm run lint: command not found"**

Add to your `package.json`:
```json
{
  "scripts": {
    "lint": "eslint . --ext .ts,.tsx,.js,.jsx"
  }
}
```

**ESLint configuration missing**

Create `.eslintrc.json`:
```json
{
  "extends": ["eslint:recommended"],
  "env": {
    "node": true,
    "es2021": true
  }
}
```

**Auto-fix linting errors**

Many linting errors can be auto-fixed:
```bash
npm run lint -- --fix
```

#### Test Failures

**"Tests failed" but tests pass locally**

- Check environment variables are set correctly
- Ensure test database/fixtures are initialized
- Verify async operations complete before assertions
- Check for race conditions in tests

**"npm test: command not found"**

Add to your `package.json`:
```json
{
  "scripts": {
    "test": "jest"  // or vitest, mocha, etc.
  }
}
```

**Specific test failing**

Run just that test to debug:
```bash
npm test -- tests/specific-test.spec.ts
```

#### Python-Specific Issues

**"mypy: command not found"**

Install mypy:
```bash
pip install mypy
```

**"pylint: command not found"**

Install pylint:
```bash
pip install pylint
```

**Type checking errors in Python**

Add type hints to your code:
```python
def process_data(data: list[str]) -> dict[str, int]:
    # implementation
```

**Pylint too strict**

Configure `.pylintrc` to adjust rules:
```ini
[MESSAGES CONTROL]
disable=C0111,  # missing-docstring
        R0903   # too-few-public-methods
```

#### General Issues

**"Quality check failed but code looks correct"**

1. Read the full error output shown by the build loop
2. Run the failing check individually to see details
3. Verify tools are installed: `npm list`, `pip list`, etc.
4. Check tool versions match project requirements
5. Update the check in `prd.json` if requirements changed

**Build loop stuck in quality check failures**

After 3 consecutive failures, you'll be prompted for action:
- **(r) Retry**: If you just fixed the issue
- **(s) Skip story**: If the issue requires more investigation
- **(c) Skip checks**: Only as last resort for urgent fixes (NOT RECOMMENDED)
- **(a) Abort**: To stop and manually fix issues

**Want to skip checks temporarily**

The build loop offers this option after 3 failures, but it's NOT RECOMMENDED.

If you must skip checks manually, temporarily edit `prd.json`:
```json
{
  "qualityChecks": [
    "bash -c \"echo \\\"Checks disabled\\\"\""
  ]
}
```

**Remember to restore proper checks before final commit!**

Use `./lib/update-quality-checks.sh` to restore standard checks for your tech stack.

## Examples

### Switching Tech Stacks Mid-Project

```bash
# Change tech stack in workflow
./workflow.sh
# Choose option 3: Change tech stack configuration
# Select new tech stack

# Update quality checks to match
./lib/update-quality-checks.sh
```

### Adding Project-Specific Checks

For a React project that also uses Prettier:

1. Edit `lib/update-quality-checks.sh`
2. Update the `react)` case:

```bash
react)
    echo '["npm run typecheck", "npm run lint", "npm run format:check", "npm test"]'
    ;;
```

3. Add `format:check` script to `package.json`:

```json
{
  "scripts": {
    "format:check": "prettier --check ."
  }
}
```

4. Run `./lib/update-quality-checks.sh` to apply

## Integration with CI/CD

The same quality checks can be used in GitHub Actions or other CI:

```yaml
# .github/workflows/ci.yml
name: CI
on: [push, pull_request]
jobs:
  quality:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      - name: Run quality checks
        run: |
          npm run typecheck
          npm run lint
          npm test
```

This ensures consistency between local development and CI.
