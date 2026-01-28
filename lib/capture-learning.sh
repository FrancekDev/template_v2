#!/bin/bash
# Helper script to capture learnings to progress.txt
# Ensures consistent formatting according to CLAUDE.md structure

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
PROGRESS_FILE="$PROJECT_ROOT/progress.txt"
BACKUP_SCRIPT="$SCRIPT_DIR/progress-backup.sh"

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo ""
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BLUE}  Capture Learning to progress.txt${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

# Check if progress.txt exists
if [ ! -f "$PROGRESS_FILE" ]; then
    echo -e "${YELLOW}⚠ progress.txt not found. Creating it...${NC}"
    echo "# Progress Log" > "$PROGRESS_FILE"
    echo "" >> "$PROGRESS_FILE"
    echo "Started: $(date +"%Y-%m-%d")" >> "$PROGRESS_FILE"
    echo "" >> "$PROGRESS_FILE"
    echo "## Codebase Patterns" >> "$PROGRESS_FILE"
    echo "" >> "$PROGRESS_FILE"
    echo "This section contains general, reusable patterns discovered during development." >> "$PROGRESS_FILE"
    echo "Update this as you learn architectural patterns, common gotchas, and useful conventions." >> "$PROGRESS_FILE"
    echo "" >> "$PROGRESS_FILE"
    echo "### Architecture" >> "$PROGRESS_FILE"
    echo "(Patterns will be added here as development progresses)" >> "$PROGRESS_FILE"
    echo "" >> "$PROGRESS_FILE"
    echo "### Testing" >> "$PROGRESS_FILE"
    echo "(Testing patterns will be added here)" >> "$PROGRESS_FILE"
    echo "" >> "$PROGRESS_FILE"
    echo "### Dependencies" >> "$PROGRESS_FILE"
    echo "(Key dependencies and their usage patterns will be documented here)" >> "$PROGRESS_FILE"
    echo "" >> "$PROGRESS_FILE"
    echo "---" >> "$PROGRESS_FILE"
    echo "" >> "$PROGRESS_FILE"
    echo "## Iteration History" >> "$PROGRESS_FILE"
    echo "" >> "$PROGRESS_FILE"
    echo -e "${GREEN}✓ Created progress.txt${NC}"
    echo ""
fi

# Get story ID
echo -e "${BLUE}Story ID${NC} (e.g., US-001):"
read -r STORY_ID

if [ -z "$STORY_ID" ]; then
    echo "Error: Story ID is required"
    exit 1
fi

# Get story title
echo ""
echo -e "${BLUE}Story Title${NC} (e.g., Implement Authentication):"
read -r STORY_TITLE

if [ -z "$STORY_TITLE" ]; then
    echo "Error: Story Title is required"
    exit 1
fi

# Get what was done
echo ""
echo -e "${BLUE}What Was Done${NC} (Enter bullet points, one per line. Press Ctrl+D when done):"
echo -e "${YELLOW}Example:${NC}"
echo "- Implemented JWT authentication with refresh tokens"
echo "- Created auth middleware for protected routes"
echo "- Added password hashing with bcrypt"
echo ""
WHAT_WAS_DONE=$(cat)

if [ -z "$WHAT_WAS_DONE" ]; then
    echo "Error: 'What Was Done' is required"
    exit 1
fi

# Get learnings
echo ""
echo -e "${BLUE}Learnings for Future Iterations${NC} (Enter bullet points, one per line. Press Ctrl+D when done):"
echo -e "${YELLOW}Example:${NC}"
echo "- JWT tokens stored in httpOnly cookies for security"
echo "- Refresh token rotation implemented in auth middleware"
echo "- Password hashing uses bcrypt with cost factor 12"
echo ""
LEARNINGS=$(cat)

if [ -z "$LEARNINGS" ]; then
    echo "Error: 'Learnings' is required"
    exit 1
fi

# Format date/time
DATETIME=$(date +"%Y-%m-%d %H:%M")

# Create backup before modifying progress.txt
if [ -f "$PROGRESS_FILE" ]; then
    echo ""
    echo "Creating backup..."
    if "$BACKUP_SCRIPT" backup "$PROGRESS_FILE" "capture-learning" > /dev/null 2>&1; then
        echo -e "${GREEN}✓ Backup created${NC}"
    else
        echo -e "${YELLOW}⚠ Could not create backup (continuing anyway)${NC}"
    fi
fi

# Create temporary file with the new entry
TEMP_FILE=$(mktemp)

cat >> "$TEMP_FILE" <<EOF
## [$STORY_ID] - $STORY_TITLE
**Date**: $DATETIME
**Status**: ✓ Complete

### What Was Done
$WHAT_WAS_DONE

### Learnings for Future Iterations
$LEARNINGS

---

EOF

# Append to progress.txt
cat "$TEMP_FILE" >> "$PROGRESS_FILE"
rm "$TEMP_FILE"

# Validate after modification
echo ""
echo "Validating progress.txt..."
if "$BACKUP_SCRIPT" validate "$PROGRESS_FILE" > /dev/null 2>&1; then
    echo -e "${GREEN}✓ Validation passed${NC}"
else
    echo -e "${YELLOW}⚠ Validation warning (file may have minor formatting issues)${NC}"
fi

echo ""
echo -e "${GREEN}✓ Learning captured successfully!${NC}"
echo ""
echo "Added to: $PROGRESS_FILE"
echo ""
echo "Entry:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "[$STORY_ID] - $STORY_TITLE"
echo "Date: $DATETIME"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
