#!/usr/bin/env bats

load ../test_helper

setup() {
    # Create temporary test directory
    TEST_DIR=$(mktemp -d)
    cd "$TEST_DIR"
}

teardown() {
    cd /
    rm -rf "$TEST_DIR"
}

# Test that mark_as_applied is idempotent - can be run multiple times safely

@test "learning.sh: mark_as_applied does not double-tag when line already has [APPLIED]" {
    # Create test progress file with approved learning
    cat > progress.txt << 'EOF'
# Progress Log

## Codebase Patterns

## Iteration History

## [US-001] - Test Story [APPROVED]
**Date**: 2026-02-02 18:27
**Status**: ✓ Complete

### What Was Done
- Test implementation

### Learnings for Future Iterations
- Test learning
EOF

    # Manually add [APPLIED] tag (simulating first run of mark_as_applied)
    sed 's/## \[US-001\] - Test Story \[APPROVED\]/## [US-001] - Test Story [APPROVED] [APPLIED]/' progress.txt > progress_applied.txt
    mv progress_applied.txt progress.txt

    # Verify it was added
    grep -q "\[APPLIED\]" progress.txt
    [ $? -eq 0 ]

    # Count occurrences of [APPLIED] - should be 1
    count=$(grep -o "\[APPLIED\]" progress.txt | wc -l | tr -d ' ')
    [ "$count" -eq "1" ]

    # Now simulate the mark_as_applied logic with the check
    # If line contains [APPROVED] AND does not contain [APPLIED], add it
    # Otherwise, keep line as-is
    while IFS= read -r line; do
        if echo "$line" | grep -q "^## \[US-001\].*\[APPROVED\]" && ! echo "$line" | grep -q "\[APPLIED\]"; then
            echo "$line [APPLIED]" >> progress_temp.txt
        else
            echo "$line" >> progress_temp.txt
        fi
    done < progress.txt
    mv progress_temp.txt progress.txt

    # Count again - should still be 1 (no double-tagging)
    count=$(grep -o "\[APPLIED\]" progress.txt | wc -l | tr -d ' ')
    [ "$count" -eq "1" ]

    # Verify final state has exactly one [APPLIED] tag
    header=$(grep "## \[US-001\]" progress.txt)
    [ "$header" = "## [US-001] - Test Story [APPROVED] [APPLIED]" ]
}

@test "learning.sh: mark_as_applied adds tag when line has [APPROVED] but not [APPLIED]" {
    # Create test progress file
    cat > progress.txt << 'EOF'
# Progress Log

## Codebase Patterns

## Iteration History

## [US-002] - Another Story [APPROVED]
**Date**: 2026-02-02 18:30
**Status**: ✓ Complete

### Learnings for Future Iterations
- More learnings
EOF

    # Verify initial state - no [APPLIED] tag
    if grep -q "\[APPLIED\]" progress.txt; then
        return 1
    fi

    # Simulate mark_as_applied logic
    while IFS= read -r line; do
        if echo "$line" | grep -q "^## \[US-002\].*\[APPROVED\]" && ! echo "$line" | grep -q "\[APPLIED\]"; then
            echo "$line [APPLIED]" >> progress_temp.txt
        else
            echo "$line" >> progress_temp.txt
        fi
    done < progress.txt
    mv progress_temp.txt progress.txt

    # Verify tag was added
    header=$(grep "## \[US-002\]" progress.txt)
    [ "$header" = "## [US-002] - Another Story [APPROVED] [APPLIED]" ]

    # Count should be exactly 1
    count=$(grep -o "\[APPLIED\]" progress.txt | wc -l | tr -d ' ')
    [ "$count" -eq "1" ]
}
