#!/bin/bash
# Helper script to review and approve/reject learnings from progress.txt
# Part of the self-updating workflow (US-006b)

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
PROGRESS_FILE="$PROJECT_ROOT/progress.txt"
BACKUP_SCRIPT="$SCRIPT_DIR/progress-backup.sh"

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

echo ""
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BLUE}  Review Learnings${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

# Check if progress.txt exists
if [ ! -f "$PROGRESS_FILE" ]; then
    echo -e "${RED}✗ Error: progress.txt not found${NC}"
    echo "  No learnings to review."
    exit 1
fi

# Create backup before making changes using centralized backup script
echo "Creating backup..."
if "$BACKUP_SCRIPT" backup "$PROGRESS_FILE" "review-learnings" > /dev/null 2>&1; then
    echo -e "${CYAN}📋 Created backup${NC}"
else
    echo -e "${YELLOW}⚠ Could not create backup via progress-backup.sh, creating simple backup${NC}"
    cp "$PROGRESS_FILE" "$PROJECT_ROOT/progress.txt.backup"
fi
echo ""

# Function to extract learning entries from progress.txt
# Returns entries that don't have [APPROVED] or [REJECTED] tags
extract_pending_learnings() {
    local in_learning=0
    local current_entry=""
    local story_header=""
    local has_tag=0

    while IFS= read -r line; do
        # Check if this is a story header line
        if echo "$line" | grep -q "^## \[US-"; then
            # Save previous entry if it exists and wasn't tagged
            if [ $in_learning -eq 1 ] && [ $has_tag -eq 0 ]; then
                echo "ENTRY_START"
                echo "$story_header"
                echo "$current_entry"
                echo "ENTRY_END"
            fi

            # Start new entry
            story_header="$line"
            current_entry=""
            in_learning=1
            has_tag=0

            # Check if header has approval/rejection tag
            if echo "$line" | grep -q "\[APPROVED\]"; then
                has_tag=1
            elif echo "$line" | grep -q "\[REJECTED"; then
                has_tag=1
            fi
        elif [ $in_learning -eq 1 ]; then
            # Check if we've reached the next section or end
            if echo "$line" | grep -q "^## \["; then
                # We've hit another [US-XXX] section, reset
                if [ $has_tag -eq 0 ]; then
                    echo "ENTRY_START"
                    echo "$story_header"
                    echo "$current_entry"
                    echo "ENTRY_END"
                fi

                story_header="$line"
                current_entry=""
                has_tag=0

                if echo "$line" | grep -q "\[APPROVED\]"; then
                    has_tag=1
                elif echo "$line" | grep -q "\[REJECTED"; then
                    has_tag=1
                fi
            elif echo "$line" | grep -q "^---$"; then
                # End of current learning entry
                if [ $has_tag -eq 0 ]; then
                    echo "ENTRY_START"
                    echo "$story_header"
                    echo "$current_entry"
                    echo "ENTRY_END"
                fi
                in_learning=0
                current_entry=""
                story_header=""
                has_tag=0
            else
                # Add line to current entry
                if [ -n "$current_entry" ]; then
                    current_entry="$current_entry"$'\n'"$line"
                else
                    current_entry="$line"
                fi
            fi
        fi
    done < "$PROGRESS_FILE"

    # Save last entry if needed
    if [ $in_learning -eq 1 ] && [ $has_tag -eq 0 ]; then
        echo "ENTRY_START"
        echo "$story_header"
        echo "$current_entry"
        echo "ENTRY_END"
    fi
}

# Extract pending learnings
PENDING=$(extract_pending_learnings)

if [ -z "$PENDING" ]; then
    echo -e "${GREEN}✓ No pending learnings to review${NC}"
    echo "  All learnings have been approved or rejected."
    echo ""
    rm "$BACKUP_FILE"
    exit 0
fi

# Count pending learnings
PENDING_COUNT=$(echo "$PENDING" | grep -c "ENTRY_START")
echo -e "${CYAN}Found $PENDING_COUNT pending learning(s) to review${NC}"
echo ""

# Process each pending learning
TEMP_FILE=$(mktemp)
cp "$PROGRESS_FILE" "$TEMP_FILE"

APPROVED_COUNT=0
REJECTED_COUNT=0
SKIPPED_COUNT=0

echo "$PENDING" | {
    entry_buffer=""
    in_entry=0
    story_header=""
    entry_content=""

    while IFS= read -r line; do
        if [ "$line" = "ENTRY_START" ]; then
            in_entry=1
            story_header=""
            entry_content=""
        elif [ "$line" = "ENTRY_END" ]; then
            # Display the entry
            echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
            echo -e "${CYAN}$story_header${NC}"
            echo ""
            echo "$entry_content"
            echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
            echo ""

            # Ask for approval
            while true; do
                echo -e "${BLUE}Review this learning:${NC}"
                echo "  (a) Approve - mark for application to skills/docs"
                echo "  (r) Reject - mark as not applicable"
                echo "  (s) Skip - review later"
                echo "  (q) Quit - stop reviewing"
                echo ""
                echo -n "Choice [a/r/s/q]: "
                read -r choice

                case "$choice" in
                    a|A)
                        # Extract story ID from header
                        STORY_ID=$(echo "$story_header" | sed 's/^## \[\([^]]*\)\].*/\1/')

                        # Update progress.txt by replacing the story header
                        NEW_HEADER=$(echo "$story_header" | sed "s/\]$/] [APPROVED]/")
                        sed -i.bak "s|^$story_header$|$NEW_HEADER|g" "$TEMP_FILE"

                        echo -e "${GREEN}✓ Approved: $STORY_ID${NC}"
                        echo ""
                        APPROVED_COUNT=$((APPROVED_COUNT + 1))
                        break
                        ;;
                    r|R)
                        # Extract story ID from header
                        STORY_ID=$(echo "$story_header" | sed 's/^## \[\([^]]*\)\].*/\1/')

                        # Ask for rejection reason
                        echo ""
                        echo -e "${BLUE}Rejection reason${NC} (optional, press Enter to skip):"
                        read -r reason

                        # Update progress.txt by replacing the story header
                        if [ -z "$reason" ]; then
                            NEW_HEADER=$(echo "$story_header" | sed "s/\]$/] [REJECTED]/")
                        else
                            NEW_HEADER=$(echo "$story_header" | sed "s/\]$/] [REJECTED: $reason]/")
                        fi
                        sed -i.bak "s|^$story_header$|$NEW_HEADER|g" "$TEMP_FILE"

                        echo -e "${RED}✗ Rejected: $STORY_ID${NC}"
                        echo ""
                        REJECTED_COUNT=$((REJECTED_COUNT + 1))
                        break
                        ;;
                    s|S)
                        STORY_ID=$(echo "$story_header" | sed 's/^## \[\([^]]*\)\].*/\1/')
                        echo -e "${YELLOW}⊝ Skipped: $STORY_ID${NC}"
                        echo ""
                        SKIPPED_COUNT=$((SKIPPED_COUNT + 1))
                        break
                        ;;
                    q|Q)
                        echo ""
                        echo -e "${YELLOW}⊝ Review stopped by user${NC}"
                        echo ""
                        break 2
                        ;;
                    *)
                        echo -e "${RED}Invalid choice. Please enter a, r, s, or q.${NC}"
                        ;;
                esac
            done

            in_entry=0
        elif [ $in_entry -eq 1 ]; then
            if [ -z "$story_header" ]; then
                story_header="$line"
            else
                if [ -n "$entry_content" ]; then
                    entry_content="$entry_content"$'\n'"$line"
                else
                    entry_content="$line"
                fi
            fi
        fi
    done

    # Save counts to a file for the parent shell to read
    echo "$APPROVED_COUNT" > /tmp/review_approved_count
    echo "$REJECTED_COUNT" > /tmp/review_rejected_count
    echo "$SKIPPED_COUNT" > /tmp/review_skipped_count
}

# Read counts from temp files
if [ -f /tmp/review_approved_count ]; then
    APPROVED_COUNT=$(cat /tmp/review_approved_count)
    REJECTED_COUNT=$(cat /tmp/review_rejected_count)
    SKIPPED_COUNT=$(cat /tmp/review_skipped_count)
    rm /tmp/review_approved_count /tmp/review_rejected_count /tmp/review_skipped_count
else
    APPROVED_COUNT=0
    REJECTED_COUNT=0
    SKIPPED_COUNT=0
fi

# Apply changes if any approvals or rejections were made
if [ $APPROVED_COUNT -gt 0 ] || [ $REJECTED_COUNT -gt 0 ]; then
    mv "$TEMP_FILE" "$PROGRESS_FILE"
    # Clean up sed backup files
    rm -f "$PROGRESS_FILE.bak"

    echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${GREEN}  Review Summary${NC}"
    echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "  ${GREEN}✓ Approved:${NC} $APPROVED_COUNT"
    echo -e "  ${RED}✗ Rejected:${NC} $REJECTED_COUNT"
    echo -e "  ${YELLOW}⊝ Skipped:${NC} $SKIPPED_COUNT"
    echo ""
    echo -e "${CYAN}Next steps:${NC}"
    echo "  - Approved learnings are marked in progress.txt"
    echo "  - Run US-006c to apply approved learnings to SKILL.md/AGENTS.md files"
    echo "  - Backup saved as: progress.txt.backup"
    echo ""
else
    rm "$TEMP_FILE"
    rm "$BACKUP_FILE"
    echo -e "${YELLOW}No changes made${NC}"
    echo ""
fi
