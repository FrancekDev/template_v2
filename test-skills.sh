#!/usr/bin/env bash
#
# test-skills.sh - Skill Testing Framework
#
# This script validates skills in the skills/ directory by checking:
# 1. SKILL.md files exist and are properly formatted
# 2. Required sections are present in SKILL.md
# 3. Skills follow the expected directory structure
#
# Usage:
#   ./test-skills.sh              # Test all skills
#   ./test-skills.sh claudeception # Test specific skill
#

set -e  # Exit on error (unless in test context)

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
SKILLS_TESTED=0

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

assert_content_exists() {
    local file="$1"
    local pattern="$2"
    local description="$3"

    TESTS_RUN=$((TESTS_RUN + 1))

    if [ ! -f "$file" ]; then
        log_error "$description - File not found: $file"
        TESTS_FAILED=$((TESTS_FAILED + 1))
        return 1
    fi

    if grep -q "$pattern" "$file"; then
        log_success "$description"
        TESTS_PASSED=$((TESTS_PASSED + 1))
        return 0
    else
        log_error "$description - Pattern not found: '$pattern'"
        TESTS_FAILED=$((TESTS_FAILED + 1))
        return 1
    fi
}

# Validate SKILL.md structure
validate_skill_md() {
    local skill_dir="$1"
    local skill_name="$2"
    local skill_file="${skill_dir}/SKILL.md"

    log_info ""
    log_info "Testing skill: ${BLUE}${skill_name}${NC}"
    log_info "========================================"

    # Test 1: SKILL.md file exists
    assert_file_exists "$skill_file" "SKILL.md exists"

    if [ ! -f "$skill_file" ]; then
        log_warning "Skipping content validation for $skill_name (SKILL.md not found)"
        return 1
    fi

    # Test 2: File is not empty
    TESTS_RUN=$((TESTS_RUN + 1))
    if [ -s "$skill_file" ]; then
        log_success "SKILL.md is not empty"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        log_error "SKILL.md is empty"
        TESTS_FAILED=$((TESTS_FAILED + 1))
        return 1
    fi

    # Test 3: File starts with markdown header
    TESTS_RUN=$((TESTS_RUN + 1))
    if head -n 1 "$skill_file" | grep -q "^#"; then
        log_success "SKILL.md starts with markdown header"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        log_error "SKILL.md does not start with markdown header"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi

    # Test 4: Contains "What" or "Overview" section
    TESTS_RUN=$((TESTS_RUN + 1))
    if grep -qi "^##.*\(what\|overview\)" "$skill_file"; then
        log_success "Contains 'What' or 'Overview' section"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        log_warning "Missing 'What' or 'Overview' section (recommended)"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    fi

    # Test 5: Contains "When" or "Usage" section
    TESTS_RUN=$((TESTS_RUN + 1))
    if grep -qi "^##.*\(when\|usage\|how\)" "$skill_file"; then
        log_success "Contains 'When' or 'Usage' section"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        log_warning "Missing 'When' or 'Usage' section (recommended)"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    fi

    # Test 6: Contains examples or code blocks
    TESTS_RUN=$((TESTS_RUN + 1))
    if grep -q '```' "$skill_file"; then
        log_success "Contains code examples"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        log_warning "No code examples found (consider adding examples)"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    fi

    # Test 7: File size is reasonable (at least 100 bytes, warn if over 50KB)
    local file_size=$(wc -c < "$skill_file" | tr -d ' ')
    TESTS_RUN=$((TESTS_RUN + 1))
    if [ "$file_size" -ge 100 ]; then
        if [ "$file_size" -gt 51200 ]; then
            log_warning "SKILL.md is large (${file_size} bytes) - consider breaking into multiple files"
        else
            log_success "SKILL.md has reasonable size (${file_size} bytes)"
        fi
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        log_error "SKILL.md is too small (${file_size} bytes) - may be incomplete"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi

    SKILLS_TESTED=$((SKILLS_TESTED + 1))
    return 0
}

# Test all skills in skills/ directory
test_all_skills() {
    local skills_dir="skills"

    if [ ! -d "$skills_dir" ]; then
        log_error "Skills directory not found: $skills_dir"
        exit 1
    fi

    log_info ""
    log_info "========================================="
    log_info "Skill Testing Framework"
    log_info "========================================="
    log_info "Testing skills in: $skills_dir"
    log_info ""

    # Find all skill directories (directories containing SKILL.md)
    local skill_count=0
    for skill_dir in "$skills_dir"/*; do
        if [ -d "$skill_dir" ]; then
            local skill_name=$(basename "$skill_dir")
            validate_skill_md "$skill_dir" "$skill_name"
            skill_count=$((skill_count + 1))
        fi
    done

    if [ "$skill_count" -eq 0 ]; then
        log_warning "No skill directories found in $skills_dir"
    fi
}

# Test specific skill
test_specific_skill() {
    local skill_name="$1"
    local skill_dir="skills/${skill_name}"

    log_info ""
    log_info "========================================="
    log_info "Skill Testing Framework"
    log_info "========================================="
    log_info "Testing specific skill: $skill_name"
    log_info ""

    if [ ! -d "$skill_dir" ]; then
        log_error "Skill directory not found: $skill_dir"
        exit 1
    fi

    validate_skill_md "$skill_dir" "$skill_name"
}

# Print summary
print_summary() {
    log_info ""
    log_info "========================================="
    log_info "Test Summary"
    log_info "========================================="
    log_info "Skills Tested:  $SKILLS_TESTED"
    log_info "Tests Run:      $TESTS_RUN"
    log_success "Tests Passed:   $TESTS_PASSED"
    if [ "$TESTS_FAILED" -gt 0 ]; then
        log_error "Tests Failed:   $TESTS_FAILED"
    else
        log_info "Tests Failed:   $TESTS_FAILED"
    fi
    log_info ""

    if [ "$TESTS_FAILED" -eq 0 ]; then
        echo -e "${GREEN}✓ All tests passed!${NC}"
        return 0
    else
        echo -e "${RED}✗ Some tests failed.${NC}"
        return 1
    fi
}

# Main function
main() {
    # Check if specific skill argument provided
    if [ $# -eq 1 ]; then
        test_specific_skill "$1"
    else
        test_all_skills
    fi

    print_summary
}

# Run main function
main "$@"
