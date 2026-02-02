#!/usr/bin/env bash
# test_helper.bash - Common test utilities and fixtures

# Setup a clean test environment
setup_test_env() {
    export TEST_DIR="${BATS_TEST_TMPDIR}/test_env"
    export PROJECT_ROOT="$TEST_DIR"
    export PROGRESS_FILE="$TEST_DIR/progress.txt"
    export PRD_FILE="$TEST_DIR/prd.json"
    export BACKUP_DIR="$TEST_DIR/.backups"

    mkdir -p "$TEST_DIR"
    mkdir -p "$BACKUP_DIR"
}

# Create a minimal valid progress.txt
create_minimal_progress() {
    cat > "$PROGRESS_FILE" <<'EOF'
# Progress Log

## Codebase Patterns

## Iteration History
EOF
}

# Create a progress.txt with test data
create_progress_with_stories() {
    cat > "$PROGRESS_FILE" <<'EOF'
# Progress Log

## Codebase Patterns

### Testing Patterns
- Use BATS for shell script testing
- Keep test fixtures minimal

## Iteration History

## US-001 - Test Story
**Date**: 2026-02-02 10:00
**Status**: ✓ Complete

### What Was Done
- Created test fixture

### Learnings for Future Iterations
- Test learning 1
- Test learning 2

## US-002a - Extended Story ID Test
**Date**: 2026-02-02 10:30
**Status**: ✓ Complete

### What Was Done
- Tested extended story ID format

### Learnings for Future Iterations
- Extended IDs work correctly
EOF
}

# Create a minimal valid prd.json
create_minimal_prd() {
    cat > "$PRD_FILE" <<'EOF'
{
  "title": "Test Project",
  "techStack": "documentation",
  "qualityChecks": ["test -f README.md"],
  "userStories": []
}
EOF
}

# Create a prd.json with test stories
create_prd_with_stories() {
    cat > "$PRD_FILE" <<'EOF'
{
  "title": "Test Project",
  "techStack": "documentation",
  "qualityChecks": ["test -f README.md"],
  "userStories": [
    {
      "id": "US-001",
      "title": "Test Story 1",
      "passes": false
    },
    {
      "id": "US-002",
      "title": "Test Story 2",
      "passes": true
    }
  ]
}
EOF
}

# Assert file exists
assert_file_exists() {
    local file="$1"
    [ -f "$file" ] || {
        echo "File does not exist: $file" >&2
        return 1
    }
}

# Assert file contains string
assert_file_contains() {
    local file="$1"
    local pattern="$2"
    grep -q "$pattern" "$file" || {
        echo "File does not contain pattern: $pattern" >&2
        echo "File contents:" >&2
        cat "$file" >&2
        return 1
    }
}

# Assert string equals
assert_equals() {
    local actual="$1"
    local expected="$2"
    [ "$actual" = "$expected" ] || {
        echo "Expected: $expected" >&2
        echo "Actual: $actual" >&2
        return 1
    }
}
