#!/bin/bash
# Check progress.txt size and warn if consolidation is needed

set -e

PROGRESS_FILE="progress.txt"
WARN_SIZE_MB=1
ERROR_SIZE_MB=5

# Get file size in bytes
if [[ "$OSTYPE" == "darwin"* ]]; then
    file_size=$(stat -f%z "$PROGRESS_FILE" 2>/dev/null || echo "0")
else
    file_size=$(stat -c%s "$PROGRESS_FILE" 2>/dev/null || echo "0")
fi

# Convert to MB
size_mb=$((file_size / 1024 / 1024))

# Check thresholds
if [ $size_mb -ge $ERROR_SIZE_MB ]; then
    echo "❌ ERROR: progress.txt is ${size_mb}MB (threshold: ${ERROR_SIZE_MB}MB)"
    echo ""
    echo "The progress file is too large and will cause excessive token usage."
    echo "Please run consolidation immediately:"
    echo "  ./lib/learning.sh consolidate"
    echo ""
    exit 1
elif [ $size_mb -ge $WARN_SIZE_MB ]; then
    echo "⚠️  WARNING: progress.txt is ${size_mb}MB (threshold: ${WARN_SIZE_MB}MB)"
    echo ""
    echo "Consider running consolidation to reduce token usage:"
    echo "  ./lib/learning.sh consolidate"
    echo ""
    # Return 0 (warning, not error)
    exit 0
fi

# Size is OK
exit 0
