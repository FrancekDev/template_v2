# Dependency Management

This document explains how the template handles dependencies and provides installation instructions for all required and optional tools.

## Core Dependencies

These dependencies are required for the template to function:

### 1. Git
**Required by:** All phases
**Installation:**
- macOS: `xcode-select --install` or download from [git-scm.com](https://git-scm.com/downloads)
- Linux: `sudo apt-get install git` (Debian/Ubuntu) or `sudo yum install git` (RHEL/CentOS)
- Windows: Download from [git-scm.com](https://git-scm.com/downloads)

**Verification:**
```bash
git --version
```

### 2. jq (JSON processor)
**Required by:** Phase 6 (Build), Ralph loop
**Installation:**
- macOS: `brew install jq`
- Linux: `sudo apt-get install jq` (Debian/Ubuntu) or `sudo yum install jq` (RHEL/CentOS)
- Windows: Download from [stedolan.github.io/jq](https://stedolan.github.io/jq/)

**Verification:**
```bash
jq --version
```

### 3. Claude Code CLI
**Required by:** All phases that interact with AI
**Installation:**
Follow the installation guide at [github.com/anthropics/claude-code](https://github.com/anthropics/claude-code)

**Verification:**
```bash
claude --version
```

## Tech Stack Dependencies

Depending on your selected tech stack, you'll need additional tools:

### Node.js/TypeScript/React/Next.js
**Required for:** Node.js-based projects
**Installation:**
Download from [nodejs.org](https://nodejs.org/)

**Verification:**
```bash
node --version
npm --version
```

**Quality Check Dependencies:**
- `npm install` - Installs project dependencies
- `npm run typecheck` - Requires TypeScript: `npm install -D typescript`
- `npm run lint` - Requires ESLint: `npm install -D eslint`
- `npm test` - Requires test framework (Jest, Vitest, etc.)

### Python
**Required for:** Python-based projects
**Installation:**
Download from [python.org](https://www.python.org/downloads/)

**Verification:**
```bash
python3 --version
pip3 --version
```

**Quality Check Dependencies:**
- `pip install -r requirements.txt` - Installs project dependencies
- `mypy` - Type checking: `pip install mypy`
- `pylint` or `flake8` - Linting: `pip install pylint flake8`
- `pytest` - Testing: `pip install pytest`

### Go
**Required for:** Go-based projects
**Installation:**
Download from [go.dev](https://go.dev/doc/install)

**Verification:**
```bash
go version
```

**Quality Check Dependencies:**
- `go test ./...` - Built-in testing
- `go vet ./...` - Built-in linting
- `golangci-lint` - Advanced linting: Follow [golangci-lint.run](https://golangci-lint.run/usage/install/)

## Optional Dependencies

These dependencies enhance the template but are not strictly required:

### ShellCheck
**Used for:** Bash script linting in quality checks
**Installation:**
- macOS: `brew install shellcheck`
- Linux: `sudo apt-get install shellcheck`
- Windows: Download from [github.com/koalaman/shellcheck](https://github.com/koalaman/shellcheck)

**Verification:**
```bash
shellcheck --version
```

### Google Chrome
**Required for:** Agent-browser skill
**Installation:**
Download from [google.com/chrome](https://www.google.com/chrome/)

**Verification:**
- macOS: Check if `/Applications/Google Chrome.app` exists
- Linux: `google-chrome --version` or `chromium-browser --version`

## Dependency Checking

### Automatic Checks

The template automatically checks for dependencies when you run:
- `./one-time-setup.sh` - Checks core dependencies
- `./phases/2-generate-prd.sh` - Checks Claude Code
- `./phases/6-build.sh` - Checks git, jq, and Claude Code
- `./ralph-loop.sh` - Checks all required dependencies and quality check tools

### Manual Checks

You can manually check dependencies using the library:
```bash
source lib/check-dependencies.sh

# Check all core dependencies
check_all_core_dependencies

# Check specific tools
check_git
check_jq true  # true = required
check_claude
check_node true
check_python false  # false = optional
check_chrome false
check_shellcheck
```

### Skipping Dependency Checks

**Not recommended**, but you can skip dependency checks:
```bash
SKIP_DEPENDENCY_CHECK=1 ./one-time-setup.sh
SKIP_DEPENDENCY_CHECK=1 ./ralph-loop.sh
SKIP_DEPENDENCY_CHECK=1 ./phases/6-build.sh
```

**Warning:** Skipping checks may result in cryptic errors during execution if dependencies are actually missing.

## Quality Check Dependencies

Quality checks defined in `prd.json` may require additional tools. The template automatically detects and reports missing tools.

### Common Quality Check Tools

**TypeScript/Node.js:**
```json
"qualityChecks": [
  "npm run typecheck",
  "npm run lint",
  "npm test"
]
```
Requires: `typescript`, `eslint`, and a test framework installed via npm

**Python:**
```json
"qualityChecks": [
  "mypy .",
  "pylint src/",
  "pytest"
]
```
Requires: `mypy`, `pylint`, `pytest` installed via pip

**Go:**
```json
"qualityChecks": [
  "go test ./...",
  "go vet ./...",
  "golangci-lint run"
]
```
Requires: Go installed, `golangci-lint` optionally

**Shell scripts:**
```json
"qualityChecks": [
  "shellcheck phases/*.sh lib/*.sh"
]
```
Requires: `shellcheck` (often optional with fallback)

### Updating Quality Checks

Quality checks are automatically configured based on your tech stack:
```bash
./lib/update-quality-checks.sh
```

This script:
1. Reads your tech stack from `.template-config`
2. Updates `prd.json` with appropriate quality checks
3. Ensures all quality check tools are documented

## Troubleshooting

### "Command not found" errors

If you see errors like `git: command not found` or `jq: command not found`:
1. Install the missing tool (see installation instructions above)
2. Verify installation with the verification command
3. Restart your terminal session
4. Run the setup/phase script again

### Permission errors

If you see permission errors when installing tools:
- macOS/Linux: Use `sudo` for system-wide installation
- Or use version managers (nvm for Node, pyenv for Python, etc.) for user-level installation

### PATH issues

If a tool is installed but not found:
1. Check if it's in your PATH: `echo $PATH`
2. Find where it's installed: `which <tool-name>`
3. Add the installation directory to your PATH in `~/.bashrc` or `~/.zshrc`:
   ```bash
   export PATH="/path/to/tool:$PATH"
   ```
4. Reload your shell: `source ~/.bashrc` or `source ~/.zshrc`

### Missing quality check tools

If quality checks fail due to missing tools:
1. Check the error message to identify the missing tool
2. Install it according to your tech stack (see above)
3. Or temporarily skip the check by updating `prd.json`
4. Or skip all dependency checks: `SKIP_DEPENDENCY_CHECK=1`

## Best Practices

1. **Install core dependencies first:** Run `./one-time-setup.sh` and fix any missing dependencies before proceeding
2. **Use version managers:** Tools like `nvm`, `pyenv`, `gvm` make it easier to manage multiple versions
3. **Don't skip checks in production:** Only use `SKIP_DEPENDENCY_CHECK=1` for testing or debugging
4. **Keep tools updated:** Regularly update your dependencies for security and features
5. **Document custom dependencies:** If you add custom quality checks, document the required tools in your project README
