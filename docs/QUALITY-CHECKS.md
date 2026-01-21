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

## Build Phase Behavior

During Phase 6 (Ralph autonomous build loop):

1. **Before Each Commit**: ALL quality checks run
2. **If Any Check Fails**: Code is NOT committed
3. **Agent Iterates**: Fixes issues until checks pass
4. **Only Then**: Commits the working code

This ensures:
- No broken code in your git history
- Quality standards maintained automatically
- Type safety, code style, and tests enforced

## Troubleshooting

### "npm run typecheck: command not found"
Add to your `package.json`:
```json
{
  "scripts": {
    "typecheck": "tsc --noEmit"
  }
}
```

### "mypy: command not found"
Install mypy:
```bash
pip install mypy
```

### "Quality check failed but code looks correct"
1. Check the specific error message
2. Verify tools are installed: `npm list`, `pip list`, etc.
3. Run the failing check manually to debug
4. Update the check in `prd.json` if needed

### "Want to skip checks for testing"
Not recommended, but you can temporarily edit `prd.json`:
```json
{
  "qualityChecks": [
    "bash -c \"echo \\\"Checks disabled\\\"\""
  ]
}
```

**Remember to restore proper checks before final commit!**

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
