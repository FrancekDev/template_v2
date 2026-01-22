#!/usr/bin/env bash
#
# run-tests.sh - End-to-End Test for Template Workflow
#
# This script validates the template workflow by:
# 1. Setting up a test project environment
# 2. Copying workflow files to test project
# 3. Validating file structure and dependencies
# 4. Running basic workflow validation tests
# 5. Cleaning up test environment
#

set -e  # Exit on error

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Test counters
TESTS_RUN=0
TESTS_PASSED=0
TESTS_FAILED=0

# Test project directory
TEST_DIR="tests/sample-nodejs-project"
TEST_WORKDIR="${TEST_DIR}/workspace"

# Logging functions
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[PASS]${NC} $1"
}

log_error() {
    echo -e "${RED}[FAIL]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

# Test assertion function
assert_file_exists() {
    local file="$1"
    local description="$2"

    TESTS_RUN=$((TESTS_RUN + 1))

    if [ -f "$file" ]; then
        log_success "$description"
        TESTS_PASSED=$((TESTS_PASSED + 1))
        return 0
    else
        log_error "$description - File not found: $file"
        TESTS_FAILED=$((TESTS_FAILED + 1))
        return 1
    fi
}

assert_dir_exists() {
    local dir="$1"
    local description="$2"

    TESTS_RUN=$((TESTS_RUN + 1))

    if [ -d "$dir" ]; then
        log_success "$description"
        TESTS_PASSED=$((TESTS_PASSED + 1))
        return 0
    else
        log_error "$description - Directory not found: $dir"
        TESTS_FAILED=$((TESTS_FAILED + 1))
        return 1
    fi
}

assert_command_exists() {
    local cmd="$1"
    local description="$2"

    TESTS_RUN=$((TESTS_RUN + 1))

    if command -v "$cmd" >/dev/null 2>&1; then
        log_success "$description"
        TESTS_PASSED=$((TESTS_PASSED + 1))
        return 0
    else
        log_error "$description - Command not found: $cmd"
        TESTS_FAILED=$((TESTS_FAILED + 1))
        return 1
    fi
}

# Cleanup function
cleanup() {
    log_info "Cleaning up test environment..."
    if [ -d "$TEST_WORKDIR" ]; then
        rm -rf "$TEST_WORKDIR"
        log_info "Removed test workspace: $TEST_WORKDIR"
    fi
}

# Setup test environment
setup_test_environment() {
    log_info "Setting up test environment..."

    # Create test workspace
    mkdir -p "$TEST_WORKDIR"

    # Copy essential workflow files
    log_info "Copying workflow files to test workspace..."
    cp workflow.sh "$TEST_WORKDIR/"
    cp ralph-loop.sh "$TEST_WORKDIR/"
    cp CLAUDE.md "$TEST_WORKDIR/"
    cp -r phases "$TEST_WORKDIR/"
    cp -r lib "$TEST_WORKDIR/"

    # Copy test PRD
    cp tests/prd-test.json "$TEST_WORKDIR/prd.json"

    # Create .template-config for nodejs
    cat > "$TEST_WORKDIR/.template-config" <<EOF
# Template Configuration
# Generated: $(date +%Y-%m-%d\ %H:%M:%S)

TECH_STACK=nodejs
PROJECT_NAME=Calculator Test Project
EOF

    log_success "Test environment created at: $TEST_WORKDIR"
}

# Test Suite 1: Validate Core Dependencies
test_dependencies() {
    log_info ""
    log_info "====================================="
    log_info "Test Suite 1: Core Dependencies"
    log_info "====================================="

    assert_command_exists "bash" "Bash shell is available"
    assert_command_exists "git" "Git is available"
    assert_command_exists "jq" "jq is available for JSON processing"
}

# Test Suite 2: Validate Template Structure
test_template_structure() {
    log_info ""
    log_info "====================================="
    log_info "Test Suite 2: Template File Structure"
    log_info "====================================="

    # Core workflow files
    assert_file_exists "workflow.sh" "workflow.sh exists"
    assert_file_exists "ralph-loop.sh" "ralph-loop.sh exists"
    assert_file_exists "CLAUDE.md" "CLAUDE.md exists"
    assert_file_exists "WORKFLOW.md" "WORKFLOW.md exists"
    assert_file_exists "README.md" "README.md exists"
    assert_file_exists "CONTRIBUTING.md" "CONTRIBUTING.md exists"
    assert_file_exists "prd.json" "prd.json exists"

    # Directories
    assert_dir_exists "phases" "phases/ directory exists"
    assert_dir_exists "lib" "lib/ directory exists"
    assert_dir_exists "skills" "skills/ directory exists"
    assert_dir_exists "examples" "examples/ directory exists"
    assert_dir_exists "docs" "docs/ directory exists"

    # Phase scripts
    assert_file_exists "phases/1-discover.sh" "Phase 1 script exists"
    assert_file_exists "phases/2-generate-prd.sh" "Phase 2 script exists"
    assert_file_exists "phases/3-architecture.sh" "Phase 3 script exists"
    assert_file_exists "phases/4-edge-cases.sh" "Phase 4 script exists"
    assert_file_exists "phases/5-validate.sh" "Phase 5 script exists"
    assert_file_exists "phases/6-build.sh" "Phase 6 script exists"

    # Helper scripts
    assert_file_exists "lib/capture-learning.sh" "capture-learning.sh exists"
    assert_file_exists "lib/review-learnings.sh" "review-learnings.sh exists"
    assert_file_exists "lib/apply-learnings.sh" "apply-learnings.sh exists"
    assert_file_exists "lib/update-quality-checks.sh" "update-quality-checks.sh exists"
}

# Test Suite 3: Validate Test Project Setup
test_test_project() {
    log_info ""
    log_info "====================================="
    log_info "Test Suite 3: Test Project Setup"
    log_info "====================================="

    assert_dir_exists "$TEST_DIR" "Test directory exists"
    assert_file_exists "tests/prd-test.json" "Test PRD exists"
    assert_dir_exists "$TEST_WORKDIR" "Test workspace created"
    assert_file_exists "$TEST_WORKDIR/workflow.sh" "workflow.sh copied to workspace"
    assert_file_exists "$TEST_WORKDIR/ralph-loop.sh" "ralph-loop.sh copied to workspace"
    assert_file_exists "$TEST_WORKDIR/CLAUDE.md" "CLAUDE.md copied to workspace"
    assert_file_exists "$TEST_WORKDIR/prd.json" "prd.json copied to workspace"
    assert_file_exists "$TEST_WORKDIR/.template-config" ".template-config created"
    assert_dir_exists "$TEST_WORKDIR/phases" "phases/ directory copied"
    assert_dir_exists "$TEST_WORKDIR/lib" "lib/ directory copied"
}

# Test Suite 4: Validate PRD JSON Structure
test_prd_structure() {
    log_info ""
    log_info "====================================="
    log_info "Test Suite 4: PRD JSON Structure"
    log_info "====================================="

    TESTS_RUN=$((TESTS_RUN + 1))
    if jq empty tests/prd-test.json 2>/dev/null; then
        log_success "Test PRD is valid JSON"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        log_error "Test PRD is not valid JSON"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi

    TESTS_RUN=$((TESTS_RUN + 1))
    if jq -e '.userStories' tests/prd-test.json >/dev/null 2>&1; then
        log_success "Test PRD has userStories array"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        log_error "Test PRD missing userStories array"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi

    TESTS_RUN=$((TESTS_RUN + 1))
    if jq -e '.qualityChecks' tests/prd-test.json >/dev/null 2>&1; then
        log_success "Test PRD has qualityChecks array"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        log_error "Test PRD missing qualityChecks array"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi

    # Validate user stories have required fields
    local story_count=$(jq '.userStories | length' tests/prd-test.json)
    log_info "Test PRD contains $story_count user stories"

    TESTS_RUN=$((TESTS_RUN + 1))
    if [ "$story_count" -gt 0 ]; then
        log_success "Test PRD has at least one user story"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        log_error "Test PRD has no user stories"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
}

# Test Suite 5: Validate Skills
test_skills() {
    log_info ""
    log_info "====================================="
    log_info "Test Suite 5: Integrated Skills"
    log_info "====================================="

    assert_dir_exists "skills/claudeception" "Claudeception skill exists"
    assert_dir_exists "skills/agent-browser" "Agent-browser skill exists"
    assert_dir_exists "skills/compound-engineering" "Compound-engineering skill exists"

    # Check for SKILL.md files
    assert_file_exists "skills/claudeception/SKILL.md" "Claudeception SKILL.md exists"
    assert_file_exists "skills/agent-browser/SKILL.md" "Agent-browser SKILL.md exists"
    assert_file_exists "skills/compound-engineering/SKILL.md" "Compound-engineering SKILL.md exists"
}

# Print test summary
print_summary() {
    log_info ""
    log_info "====================================="
    log_info "Test Summary"
    log_info "====================================="
    log_info "Total Tests: $TESTS_RUN"
    log_success "Passed: $TESTS_PASSED"

    if [ $TESTS_FAILED -gt 0 ]; then
        log_error "Failed: $TESTS_FAILED"
        log_info ""
        log_error "Some tests failed. Please review the output above."
        return 1
    else
        log_info ""
        log_success "All tests passed! ✓"
        return 0
    fi
}

# Main execution
main() {
    log_info "Starting End-to-End Template Tests..."
    log_info ""

    # Run test suites
    test_dependencies
    test_template_structure

    # Setup test environment
    setup_test_environment

    # Run test project validation
    test_test_project
    test_prd_structure
    test_skills

    # Print summary
    print_summary
    local exit_code=$?

    # Cleanup
    cleanup

    exit $exit_code
}

# Run main function
main
