#!/bin/bash
# run-tests.sh - Run all BATS tests

set -e

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

echo "Running BATS test suite..."
echo ""

# Check if bats is installed
if ! command -v bats &> /dev/null; then
    echo -e "${RED}✗ BATS not installed${NC}"
    echo "Install with: brew install bats-core"
    exit 1
fi

# Run all tests
if bats test/**/*.bats; then
    echo ""
    echo -e "${GREEN}✓ All tests passed${NC}"
    exit 0
else
    echo ""
    echo -e "${RED}✗ Some tests failed${NC}"
    exit 1
fi
