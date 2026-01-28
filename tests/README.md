# End-to-End Testing for Template Workflow

This directory contains end-to-end tests that validate the complete template workflow from setup through autonomous build.

## Overview

The test suite validates that:
- All required files and directories exist
- Core dependencies are available (bash, git, jq)
- Phase scripts are present and properly structured
- Skills are integrated correctly
- PRD JSON structure is valid
- Helper scripts exist and are functional

## Quick Start

Run all tests:
```bash
./run-tests.sh
```

The script will:
1. Validate core dependencies (bash, git, jq)
2. Check template file structure
3. Set up a temporary test environment
4. Copy workflow files to test workspace
5. Validate test PRD structure
6. Clean up test workspace
7. Report results

## Test Structure

### Test PRD (`prd-test.json`)

A minimal Node.js/TypeScript project with 3 user stories:
- **TEST-001**: Project setup (package.json, tsconfig.json, directory structure)
- **TEST-002**: Basic calculator functions (add, subtract, multiply, divide)
- **TEST-003**: README documentation

This PRD is designed to:
- Complete quickly (3 simple stories)
- Cover essential workflow elements (setup, core functionality, docs)
- Use Node.js tech stack (most common)
- Have minimal dependencies between stories
- Test quality checks (package.json and source file existence)

### Test Suites

**Suite 1: Core Dependencies**
- Validates bash, git, and jq are available
- Required for workflow to function

**Suite 2: Template File Structure**
- Checks all workflow files exist (workflow.sh, ralph-loop.sh, CLAUDE.md, etc.)
- Validates directory structure (phases/, lib/, skills/, etc.)
- Ensures phase scripts are present (1-6)
- Confirms helper scripts exist (capture-learning, review-learnings, etc.)

**Suite 3: Test Project Setup**
- Creates temporary test workspace
- Copies workflow files to workspace
- Generates .template-config for nodejs
- Validates test environment is ready

**Suite 4: PRD JSON Structure**
- Validates prd-test.json is valid JSON
- Checks required fields exist (userStories, qualityChecks)
- Ensures at least one user story is defined
- Validates story structure

**Suite 5: Integrated Skills**
- Confirms skill directories exist (claudeception, agent-browser, compound-engineering)
- Validates SKILL.md files are present
- Ensures skills are properly documented

**Suite 6: Ralph Loop Functions**
- Validates enhanced functions in ralph-loop.sh (get_current_story_id, get_prd_mtime, prompt_user_action)
- Checks per-story iteration tracking variables
- Verifies consecutive failure tracking implementation
- Confirms dependency resolution logic is present

**Suite 7: PRD Dependency Structure**
- Validates stories with dependencies exist in prd.json
- Ensures all dependency IDs reference valid stories
- Checks that priority values are valid (high/medium/low)

## Test Coverage

### What Is Tested

✓ File and directory structure
✓ Core dependencies availability
✓ Phase script existence
✓ Helper script existence
✓ Skill integration
✓ PRD JSON structure and validity
✓ Test environment setup and cleanup
✓ Ralph loop enhanced functions (US-031, US-032)
✓ Per-story iteration tracking
✓ Dependency resolution logic
✓ PRD dependency validation

### What Is NOT Tested

✗ Actual Claude API calls (requires API key and costs tokens)
✗ Full workflow execution (phases 1-6)
✗ Code generation quality
✗ Quality check execution (npm, pytest, etc.)
✗ Git operations (commit, push)
✗ Multi-iteration Ralph loop behavior

The tests focus on **structural validation** rather than **functional execution** to keep tests fast, free, and deterministic.

## Limitations

1. **No API Integration**: Tests don't call Claude API, so they can't validate:
   - Code generation quality
   - PRD creation from interview notes
   - Architecture planning
   - Edge case analysis
   - Autonomous build loop behavior

2. **No Tool Execution**: Tests don't run actual quality checks (npm, pytest) or git commands

3. **No State Validation**: Tests don't validate .workflow-state transitions or branch archiving

4. **Tech Stack Limited**: Test PRD uses only Node.js stack; other stacks (Python, Go, React) not tested

5. **Minimal PRD**: Test PRD has only 3 stories; doesn't test complex dependency chains or large projects

## Future Enhancements

Potential improvements for comprehensive testing:

- Add Python test PRD for multi-tech-stack validation
- Add integration tests that actually run quality checks (requires tools installed)
- Add git repository initialization tests
- Add state management tests (.workflow-state, .template-config)
- Add skill loading tests (if Claude Code CLI supports headless skill testing)
- Add multi-iteration Ralph loop simulation
- Add progress.txt parsing and validation tests

## Troubleshooting

### Tests Fail: "Command not found: jq"

Install jq:
```bash
# macOS
brew install jq

# Ubuntu/Debian
sudo apt-get install jq

# Other platforms: https://jqlang.github.io/jq/download/
```

### Tests Fail: Missing Files

Ensure you're running from the template root directory:
```bash
cd /path/to/template_v2
./run-tests.sh
```

### Tests Fail: Permission Denied

Make the script executable:
```bash
chmod +x run-tests.sh
```

### Want More Verbose Output

The test script already shows detailed pass/fail for each check. For bash script debugging:
```bash
bash -x run-tests.sh
```

## Manual Testing

For full workflow validation, you can manually test:

1. **Create a test project directory**:
   ```bash
   mkdir -p ~/test-template-project
   cd ~/test-template-project
   ```

2. **Copy template files**:
   ```bash
   cp -r /path/to/template_v2/* .
   ```

3. **Run workflow**:
   ```bash
   ./workflow.sh
   # Follow prompts through phases 1-6
   ```

4. **Test Ralph loop** (requires prd.json):
   ```bash
   # After phase 5 generates prd.json
   ./ralph-loop.sh 10 3  # Max 10 iterations, complete 3 stories
   ```

5. **Validate outputs**:
   - Check tasks/prd.md exists
   - Check prd.json exists with valid structure
   - Check progress.txt captures learnings
   - Check git commits were created
   - Check all user stories have passes: true

## Skill Testing Framework

### Overview

The template includes a dedicated skill testing framework via `test-skills.sh` that validates individual skills in the `skills/` directory.

### Quick Start

Test all skills:
```bash
./test-skills.sh
```

Test a specific skill:
```bash
./test-skills.sh claudeception
./test-skills.sh agent-browser
./test-skills.sh compound-engineering
```

### What Gets Tested

For each skill, the framework validates:
1. **SKILL.md exists** - Every skill must have a SKILL.md file
2. **File is not empty** - SKILL.md must contain content
3. **Markdown header** - File must start with a markdown header (#)
4. **"What" or "Overview" section** - Explains what the skill is (recommended)
5. **"When" or "Usage" section** - Explains when/how to use it (recommended)
6. **Code examples** - Contains code blocks with examples (recommended)
7. **Reasonable file size** - At least 100 bytes, warns if over 50KB

### Test Output

The script provides colored output:
- **[PASS]** - Test passed (green)
- **[FAIL]** - Test failed (red)
- **[WARN]** - Warning about recommended sections (yellow)
- **[INFO]** - Informational messages (blue)

Example output:
```
Testing skill: claudeception
========================================
[PASS] SKILL.md exists
[PASS] SKILL.md is not empty
[PASS] SKILL.md starts with markdown header
[PASS] Contains 'What' or 'Overview' section
[PASS] Contains 'When' or 'Usage' section
[PASS] Contains code examples
[PASS] SKILL.md has reasonable size (8534 bytes)

Skills Tested:  1
Tests Run:      7
Tests Passed:   7
Tests Failed:   0
```

### When to Use

Run skill tests when:
- Adding a new skill to the template
- Modifying existing SKILL.md files
- Before committing skill documentation changes
- Validating skill integration after cloning skills from external sources
- As part of pre-commit checks

### Integration with run-tests.sh

The skill testing framework is independent of `run-tests.sh` but follows the same testing patterns. You can integrate skill tests into your workflow by:

1. **Manual testing**: Run `./test-skills.sh` before commits
2. **In quality checks**: Add to prd.json qualityChecks if desired
3. **In CI/CD**: Add to automated test pipelines

## Contributing

**⚠️ IMPORTANT: Keep Tests Up-to-Date**

The test suite is **living documentation** that must evolve with the template. Whenever you:
- Add new files to the template (documentation, scripts, configs)
- Add new directories or skills
- Enhance ralph-loop.sh or workflow.sh functions
- Complete user stories that change template structure

**You MUST update run-tests.sh accordingly.** See US-033 in prd.json for requirements.

---

To add new tests:

1. **Add test function** to run-tests.sh following the pattern:
   ```bash
   test_new_feature() {
       log_info ""
       log_info "====================================="
       log_info "Test Suite N: Feature Name"
       log_info "====================================="

       assert_file_exists "path/to/file" "Description of test"
       # ... more assertions
   }
   ```

2. **Call test function** in main():
   ```bash
   main() {
       # ... existing tests
       test_new_feature
       # ...
   }
   ```

3. **Update this README** with new test suite description

4. **Run tests** to validate:
   ```bash
   ./run-tests.sh
   ```

## Related Documentation

- [WORKFLOW.md](../WORKFLOW.md) - Complete workflow process
- [RALPH.md](../RALPH.md) - Autonomous build loop details
- [examples/README.md](../examples/README.md) - Example PRD projects
- [CONTRIBUTING.md](../CONTRIBUTING.md) - How to extend the template
