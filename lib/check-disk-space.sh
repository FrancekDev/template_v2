#!/bin/bash
# Check available disk space and warn/error if low
#
# Exit codes:
#   0 - Disk space is adequate
#   1 - Disk space critically low (< 50MB)

set -e

# Thresholds in MB
WARN_THRESHOLD_MB=100
ERROR_THRESHOLD_MB=50

# Colors
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Get available disk space in current directory
get_available_space_mb() {
    if [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS: df returns 512-byte blocks, convert to MB
        df -k . | awk 'NR==2 {print int($4/1024)}'
    else
        # Linux: df -BM returns megabytes
        df -BM . | awk 'NR==2 {gsub(/M/,""); print int($4)}'
    fi
}

# Get available space
available_mb=$(get_available_space_mb)

# Check thresholds
if [ "$available_mb" -lt "$ERROR_THRESHOLD_MB" ]; then
    echo -e "${RED}✗ ERROR: Critically low disk space!${NC}"
    echo ""
    echo "Available: ${available_mb}MB"
    echo "Minimum required: ${ERROR_THRESHOLD_MB}MB"
    echo ""
    echo "Please free up disk space before continuing the build."
    echo "Actions you can take:"
    echo "  - Delete temporary files and caches"
    echo "  - Remove old build artifacts"
    echo "  - Archive or delete old projects"
    echo "  - Run: ./lib/consolidate-progress.sh (if progress.txt is large)"
    echo ""
    exit 1
elif [ "$available_mb" -lt "$WARN_THRESHOLD_MB" ]; then
    echo -e "${YELLOW}⚠ WARNING: Low disk space${NC}"
    echo ""
    echo "Available: ${available_mb}MB"
    echo "Recommended minimum: ${WARN_THRESHOLD_MB}MB"
    echo ""
    echo "Consider freeing up disk space before starting long builds."
    echo ""
    # Return 0 (warning, not error)
    exit 0
fi

# Disk space is adequate
exit 0
