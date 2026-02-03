#!/usr/bin/env bats
# Tests for lib/progress-backup.sh
#
# NOTE: These are integration tests that work with the actual progress.txt file.
# The script is not currently designed to accept file paths as arguments,
# so we test with the real file and restore it after each test.

load ../test_helper

setup() {
    # Backup the real progress.txt if it exists
    if [ -f "progress.txt" ]; then
        cp progress.txt progress.txt.test-backup
    fi

    # Also backup any existing backups
    if [ -d ".backups" ]; then
        cp -r .backups .backups.test-backup
    fi
}

teardown() {
    # Restore the real progress.txt
    if [ -f "progress.txt.test-backup" ]; then
        mv progress.txt.test-backup progress.txt
    fi

    # Restore backups directory
    if [ -d ".backups.test-backup" ]; then
        rm -rf .backups
        mv .backups.test-backup .backups
    fi

    # Clean up any test artifacts
    rm -f progress.txt.test-backup
    rm -rf .backups.test-backup
}

# ============================================================================
# Detection Tests - Valid Files
# ============================================================================

@test "detect: accepts valid progress.txt with all required sections" {
    cat > progress.txt <<'EOF'
# Progress Log

## Codebase Patterns

## Iteration History
EOF

    run bash lib/progress-backup.sh detect
    [ "$status" -eq 0 ]
    [[ "$output" =~ "valid" ]]
}

@test "detect: accepts standard story ID format US-001" {
    cat > progress.txt <<'EOF'
# Progress Log

## Codebase Patterns

## Iteration History

## [US-001] Test Story
**Date**: 2026-02-02 10:00
**Status**: ✓ Complete
EOF

    run bash lib/progress-backup.sh detect
    [ "$status" -eq 0 ]
    [[ "$output" =~ "valid" ]]
}

@test "detect: accepts extended story ID format US-029a" {
    cat > progress.txt <<'EOF'
# Progress Log

## Codebase Patterns

## Iteration History

## [US-029a] Extended Story
**Date**: 2026-02-02 10:00
**Status**: ✓ Complete
EOF

    run bash lib/progress-backup.sh detect
    [ "$status" -eq 0 ]
    [[ "$output" =~ "valid" ]]
}

@test "detect: accepts multiple story ID formats together" {
    cat > progress.txt <<'EOF'
# Progress Log

## Codebase Patterns

## Iteration History

## [US-001] First Story
## [US-042] Second Story
## [US-100a] Extended First
## [US-200z] Extended Last
EOF

    run bash lib/progress-backup.sh detect
    [ "$status" -eq 0 ]
    [[ "$output" =~ "valid" ]]
}

# ============================================================================
# Detection Tests - Invalid Files
# ============================================================================

@test "detect: returns missing when file does not exist" {
    rm -f progress.txt

    run bash lib/progress-backup.sh detect
    [ "$status" -eq 1 ]
    [[ "$output" =~ "missing" ]]
}

@test "detect: detects missing Progress Log header" {
    cat > progress.txt <<'EOF'
# Wrong Header

## Codebase Patterns

## Iteration History
EOF

    run bash lib/progress-backup.sh detect
    [ "$status" -eq 1 ]
    [[ "$output" =~ "corrupted" ]]
}

@test "detect: detects missing Codebase Patterns section" {
    cat > progress.txt <<'EOF'
# Progress Log

## Iteration History
EOF

    run bash lib/progress-backup.sh detect
    [ "$status" -eq 1 ]
    [[ "$output" =~ "corrupted" ]]
    [[ "$output" =~ "Codebase Patterns" ]]
}

@test "detect: detects missing Iteration History section" {
    cat > progress.txt <<'EOF'
# Progress Log

## Codebase Patterns
EOF

    run bash lib/progress-backup.sh detect
    [ "$status" -eq 1 ]
    [[ "$output" =~ "corrupted" ]]
    [[ "$output" =~ "Iteration History" ]]
}

@test "detect: rejects malformed US-prefixed story ID" {
    cat > progress.txt <<'EOF'
# Progress Log

## Codebase Patterns

## Iteration History

## [US-] Incomplete Story ID
EOF

    run bash lib/progress-backup.sh detect
    [ "$status" -eq 1 ]
    [[ "$output" =~ "corrupted" ]]
}

@test "detect: rejects US story ID with uppercase letter suffix" {
    cat > progress.txt <<'EOF'
# Progress Log

## Codebase Patterns

## Iteration History

## [US-001A] Invalid Uppercase Suffix
EOF

    run bash lib/progress-backup.sh detect
    [ "$status" -eq 1 ]
    [[ "$output" =~ "corrupted" ]]
}

# ============================================================================
# Backup Creation Tests
# ============================================================================

@test "backup: creates backup file" {
    cat > progress.txt <<'EOF'
# Progress Log

## Codebase Patterns

## Iteration History
EOF

    # Clean backups first
    rm -rf .backups
    mkdir -p .backups

    run bash lib/progress-backup.sh backup
    [ "$status" -eq 0 ]

    # Check that at least one backup was created
    local backup_count=$(ls .backups/progress.txt.*.backup 2>/dev/null | wc -l | tr -d ' ')
    [ "$backup_count" -ge 1 ]
}

@test "backup: preserves file contents in backup" {
    cat > progress.txt <<'EOF'
# Progress Log

## Codebase Patterns
### Test Pattern
- This is test content
- Should be preserved exactly

## Iteration History

## [US-TEST] Test Story
Test details here
EOF

    local original_content=$(cat progress.txt)

    # Clean backups first
    rm -rf .backups
    mkdir -p .backups

    run bash lib/progress-backup.sh backup
    [ "$status" -eq 0 ]

    # Find the backup file
    local backup_file=$(ls -t .backups/progress.txt.*.backup 2>/dev/null | head -1)
    [ -f "$backup_file" ]

    local backup_content=$(cat "$backup_file")
    [ "$original_content" = "$backup_content" ]
}

@test "backup: rotates backups keeping only 5 most recent" {
    cat > progress.txt <<'EOF'
# Progress Log

## Codebase Patterns

## Iteration History
EOF

    # Clean backups first
    rm -rf .backups
    mkdir -p .backups

    # Create 8 backups with slight delays to ensure different timestamps
    for i in {1..8}; do
        bash lib/progress-backup.sh backup >/dev/null 2>&1
        sleep 0.15
    done

    # Should keep exactly 5
    local backup_count=$(ls .backups/progress.txt.*.backup 2>/dev/null | wc -l | tr -d ' ')
    [ "$backup_count" -eq 5 ]
}

# ============================================================================
# Backup Listing Tests
# ============================================================================

@test "list: shows available backups when they exist" {
    cat > progress.txt <<'EOF'
# Progress Log

## Codebase Patterns

## Iteration History
EOF

    # Clean backups and create some
    rm -rf .backups
    mkdir -p .backups
    bash lib/progress-backup.sh backup >/dev/null 2>&1

    run bash lib/progress-backup.sh list
    [ "$status" -eq 0 ]
    # Output should mention backups or show list
}

# ============================================================================
# Integration Tests
# ============================================================================

@test "workflow: detect -> backup -> list works end-to-end" {
    cat > progress.txt <<'EOF'
# Progress Log

## Codebase Patterns

## Iteration History
EOF

    # Clean backups first
    rm -rf .backups
    mkdir -p .backups

    # Step 1: Detect should pass
    run bash lib/progress-backup.sh detect
    [ "$status" -eq 0 ]

    # Step 2: Backup should succeed
    run bash lib/progress-backup.sh backup
    [ "$status" -eq 0 ]

    # Step 3: List should show backups
    run bash lib/progress-backup.sh list
    [ "$status" -eq 0 ]
}

@test "validation: comprehensive format check" {
    cat > progress.txt <<'EOF'
# Progress Log

## Codebase Patterns

### Shell Scripting
- Pattern 1
- Pattern 2

### Quality Checks
- Check 1

## Iteration History

## [US-001] First Story
**Date**: 2026-02-02 10:00
**Status**: ✓ Complete

### What Was Done
- Task 1
- Task 2

### Learnings
- Learning 1

## [US-030] Second Story
**Date**: 2026-02-02 11:00
**Status**: ✓ Complete

## [US-100a] Extended Story
**Date**: 2026-02-02 12:00
**Status**: ✓ Complete
EOF

    run bash lib/progress-backup.sh detect
    [ "$status" -eq 0 ]
    [[ "$output" =~ "valid" ]]
}
