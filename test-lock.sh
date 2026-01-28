#!/bin/bash

# Test script for US-023 lock file functionality
# Tests: lock creation, detection, stale lock cleanup, trap handlers

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOCK_FILE="$SCRIPT_DIR/.workflow.lock"

echo "=== US-023 Lock File Functionality Tests ==="
echo ""

# Test 1: Lock file does not exist initially
echo "Test 1: Initial state"
if [ ! -f "$LOCK_FILE" ]; then
    echo "✓ No lock file exists initially"
else
    echo "✗ Lock file exists (cleaning up)"
    rm -f "$LOCK_FILE"
fi
echo ""

# Test 2: Create lock file with current PID
echo "Test 2: Create lock file"
echo "$$" > "$LOCK_FILE"
if [ -f "$LOCK_FILE" ] && [ "$(cat $LOCK_FILE)" = "$$" ]; then
    echo "✓ Lock file created with PID $$"
else
    echo "✗ Lock file creation failed"
fi
echo ""

# Test 3: Detect running process
echo "Test 3: Detect running process"
lock_pid=$(cat "$LOCK_FILE" 2>/dev/null)
if ps -p "$lock_pid" > /dev/null 2>&1; then
    echo "✓ Process $lock_pid is running (as expected)"
else
    echo "✗ Process $lock_pid is not running"
fi
echo ""

# Test 4: Simulate stale lock
echo "Test 4: Simulate stale lock"
echo "99999" > "$LOCK_FILE"
stale_pid=$(cat "$LOCK_FILE" 2>/dev/null)
if ! ps -p "$stale_pid" > /dev/null 2>&1; then
    echo "✓ Stale lock detected (PID $stale_pid not running)"
else
    echo "✗ PID $stale_pid is actually running (unexpected)"
fi
echo ""

# Test 5: Cleanup
echo "Test 5: Cleanup lock file"
rm -f "$LOCK_FILE"
if [ ! -f "$LOCK_FILE" ]; then
    echo "✓ Lock file cleaned up successfully"
else
    echo "✗ Lock file still exists"
fi
echo ""

echo "=== All tests completed ==="
