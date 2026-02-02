#!/bin/bash
# PRD Validation Script
# Validates prd.json structure and content before build
#
# Usage:
#   ./lib/validate-prd.sh [prd-file]
#   Returns 0 on success, 1 on validation failure

set -euo pipefail

# Configuration
PRD_FILE="${1:-prd.json}"
VALIDATION_ERRORS=()

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logging functions
log_error() {
    echo -e "${RED}✗${NC} $1" >&2
}

log_success() {
    echo -e "${GREEN}✓${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

log_info() {
    echo -e "${BLUE}ℹ${NC} $1"
}

add_error() {
    VALIDATION_ERRORS+=("$1")
}

# Check if file exists
validate_file_exists() {
    if [ ! -f "$PRD_FILE" ]; then
        log_error "File not found: $PRD_FILE"
        exit 1
    fi
}

# Validate JSON syntax
validate_json_syntax() {
    if ! jq empty "$PRD_FILE" 2>/dev/null; then
        add_error "Invalid JSON syntax in $PRD_FILE"
        return 1
    fi
    return 0
}

# Validate required root fields
validate_root_fields() {
    local required_fields=("project" "version" "qualityChecks" "userStories")

    for field in "${required_fields[@]}"; do
        if ! jq -e ".$field" "$PRD_FILE" >/dev/null 2>&1; then
            add_error "Missing required root field: '$field'"
        fi
    done
}

# Validate quality checks
validate_quality_checks() {
    # Check if qualityChecks is an array
    if ! jq -e '.qualityChecks | type == "array"' "$PRD_FILE" >/dev/null 2>&1; then
        add_error "qualityChecks must be an array"
        return 0  # Continue validation, don't exit
    fi

    # Check each quality check is a non-empty string
    local empty_checks=$(jq -r '.qualityChecks[] | select(. == null or . == "")' "$PRD_FILE" 2>/dev/null | wc -l)
    if [ "$empty_checks" -gt 0 ]; then
        add_error "Quality check commands cannot be empty strings"
    fi

    # Warn if no quality checks defined
    local check_count=$(jq '.qualityChecks | length' "$PRD_FILE" 2>/dev/null || echo "0")
    if [ "$check_count" -eq 0 ]; then
        log_warning "No quality checks defined (this is allowed but not recommended)"
    fi
}

# Validate user stories structure
validate_user_stories() {
    # Check if userStories is an array
    if ! jq -e '.userStories | type == "array"' "$PRD_FILE" >/dev/null 2>&1; then
        add_error "userStories must be an array"
        return 0  # Continue validation
    fi

    local story_count=$(jq '.userStories | length' "$PRD_FILE" 2>/dev/null || echo "0")
    if [ "$story_count" -eq 0 ]; then
        log_warning "No user stories defined in PRD"
        return 0
    fi

    # Validate each user story
    local required_story_fields=("id" "title" "description" "priority" "complexity" "passes" "acceptanceCriteria" "dependencies" "category")

    for i in $(seq 0 $((story_count - 1))); do
        local story_id=$(jq -r ".userStories[$i].id // \"MISSING\"" "$PRD_FILE")

        for field in "${required_story_fields[@]}"; do
            # Use 'has()' to check field existence (works correctly for boolean false)
            if ! jq -e ".userStories[$i] | has(\"$field\")" "$PRD_FILE" >/dev/null 2>&1; then
                add_error "Story $story_id: Missing required field '$field'"
            fi
        done

        # Validate field types
        if ! jq -e ".userStories[$i].passes | type == \"boolean\"" "$PRD_FILE" >/dev/null 2>&1; then
            add_error "Story $story_id: Field 'passes' must be a boolean (true/false)"
        fi

        if ! jq -e ".userStories[$i].acceptanceCriteria | type == \"array\"" "$PRD_FILE" >/dev/null 2>&1; then
            add_error "Story $story_id: Field 'acceptanceCriteria' must be an array"
        fi

        if ! jq -e ".userStories[$i].dependencies | type == \"array\"" "$PRD_FILE" >/dev/null 2>&1; then
            add_error "Story $story_id: Field 'dependencies' must be an array"
        fi

        # Validate priority values
        local priority=$(jq -r ".userStories[$i].priority" "$PRD_FILE" 2>/dev/null)
        if [[ ! "$priority" =~ ^(critical|high|medium|low)$ ]]; then
            add_error "Story $story_id: Invalid priority '$priority' (must be: critical, high, medium, or low)"
        fi

        # Validate complexity values
        local complexity=$(jq -r ".userStories[$i].complexity" "$PRD_FILE" 2>/dev/null)
        if [[ ! "$complexity" =~ ^(simple|medium|complex)$ ]]; then
            add_error "Story $story_id: Invalid complexity '$complexity' (must be: simple, medium, or complex)"
        fi
    done
}

# Validate dependency references
validate_dependencies() {
    # Get all story IDs
    local all_ids=$(jq -r '.userStories[].id' "$PRD_FILE" 2>/dev/null | sort)

    # Check each story's dependencies reference valid IDs
    local story_count=$(jq '.userStories | length' "$PRD_FILE" 2>/dev/null)

    for i in $(seq 0 $((story_count - 1))); do
        local story_id=$(jq -r ".userStories[$i].id" "$PRD_FILE" 2>/dev/null)
        local deps=$(jq -r ".userStories[$i].dependencies[]?" "$PRD_FILE" 2>/dev/null)

        if [ -n "$deps" ]; then
            while IFS= read -r dep; do
                if ! echo "$all_ids" | grep -qx "$dep"; then
                    add_error "Story $story_id: Invalid dependency reference '$dep' (story does not exist)"
                fi
            done <<< "$deps"
        fi
    done
}

# Detect circular dependencies
detect_circular_dependencies() {
    local story_count=$(jq '.userStories | length' "$PRD_FILE" 2>/dev/null)

    # Build dependency graph and check for cycles using DFS
    for i in $(seq 0 $((story_count - 1))); do
        local story_id=$(jq -r ".userStories[$i].id" "$PRD_FILE" 2>/dev/null)

        # Track visited nodes and recursion stack
        local visited=()
        local rec_stack=()

        if has_cycle "$story_id" "$story_id"; then
            add_error "Circular dependency detected involving story: $story_id"
        fi
    done
}

# Helper function to detect cycles using DFS
has_cycle() {
    local current_id=$1
    local start_id=$2
    local visited_path=${3:-""}

    # Append current node to path
    if [ -n "$visited_path" ]; then
        visited_path="$visited_path -> $current_id"
    else
        visited_path="$current_id"
    fi

    # Get dependencies of current story
    local deps=$(jq -r ".userStories[] | select(.id == \"$current_id\") | .dependencies[]?" "$PRD_FILE" 2>/dev/null)

    if [ -n "$deps" ]; then
        while IFS= read -r dep; do
            # Check if we've returned to the start (cycle detected)
            if [ "$dep" = "$start_id" ]; then
                add_error "Circular dependency path: $visited_path -> $dep"
                return 0
            fi

            # Check if we've seen this node in current path
            if echo "$visited_path" | grep -q "$dep"; then
                add_error "Circular dependency path: $visited_path -> $dep"
                return 0
            fi

            # Recursively check dependencies
            if has_cycle "$dep" "$start_id" "$visited_path"; then
                return 0
            fi
        done <<< "$deps"
    fi

    return 1
}

# Check for duplicate story IDs
validate_unique_ids() {
    local duplicate_ids=$(jq -r '.userStories[].id' "$PRD_FILE" 2>/dev/null | sort | uniq -d)

    if [ -n "$duplicate_ids" ]; then
        while IFS= read -r dup_id; do
            add_error "Duplicate story ID found: $dup_id"
        done <<< "$duplicate_ids"
    fi
}

# Main validation function
main() {
    log_info "Validating $PRD_FILE..."
    echo ""

    # Run all validations
    validate_file_exists

    if ! validate_json_syntax; then
        log_error "JSON syntax validation failed"
        log_error "Run 'jq . $PRD_FILE' to see detailed syntax errors"
        exit 1
    fi
    log_success "Valid JSON syntax"

    validate_root_fields
    validate_quality_checks
    validate_user_stories
    validate_dependencies
    validate_unique_ids
    detect_circular_dependencies

    # Report results
    echo ""
    if [ ${#VALIDATION_ERRORS[@]} -eq 0 ]; then
        log_success "════════════════════════════════════════════════════════════"
        log_success "PRD validation passed! No issues found."
        log_success "════════════════════════════════════════════════════════════"
        exit 0
    else
        log_error "════════════════════════════════════════════════════════════"
        log_error "PRD validation failed with ${#VALIDATION_ERRORS[@]} error(s):"
        log_error "════════════════════════════════════════════════════════════"
        echo ""

        for error in "${VALIDATION_ERRORS[@]}"; do
            log_error "$error"
        done

        echo ""
        log_info "Fix the errors above and run validation again:"
        log_info "  ./lib/validate-prd.sh $PRD_FILE"
        echo ""
        exit 1
    fi
}

# Run main function
main
