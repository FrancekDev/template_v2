#!/bin/bash
# lib/learning.sh - Consolidated learning management script
# Merges: capture-learning.sh, review-learnings.sh, apply-learnings.sh, consolidate-progress.sh
#
# Usage:
#   ./lib/learning.sh capture      - Capture a new learning to progress.txt
#   ./lib/learning.sh review       - Review and approve/reject learnings
#   ./lib/learning.sh apply        - Apply approved learnings to skills/docs
#   ./lib/learning.sh consolidate  - Consolidate and archive old learnings
#   ./lib/learning.sh --help       - Show this help message

set -euo pipefail

# Cleanup temp files on exit
TEMP_FILES=()
cleanup() {
    for temp in "${TEMP_FILES[@]}"; do
        rm -f "$temp" 2>/dev/null || true
    done
}
trap cleanup EXIT

# Get script directory and project root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# File paths
PROGRESS_FILE="$PROJECT_ROOT/progress.txt"
ARCHIVE_FILE="$PROJECT_ROOT/progress-archive.txt"
BACKUP_SCRIPT="$SCRIPT_DIR/progress-backup.sh"
LOG_DIR="$PROJECT_ROOT/logs"
LOG_FILE="$LOG_DIR/apply-learnings.log"
BACKUP_DIR="$PROJECT_ROOT/.backups"

# Colors for output
BLUE='\033[0;34m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Logging function
log_message() {
    local message="$1"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    mkdir -p "$LOG_DIR"
    echo "[$timestamp] $message" >> "$LOG_FILE"
}

# Create backup function using centralized backup script
create_backup() {
    local file="$1"
    local reason="${2:-backup}"

    if [ -f "$BACKUP_SCRIPT" ]; then
        local backup_file=$("$BACKUP_SCRIPT" backup "$file" "$reason" 2>&1)
        log_message "Created backup: $backup_file"
        echo "$backup_file"
    else
        # Fallback to old method if backup script not found
        local timestamp=$(date '+%Y%m%d_%H%M%S')
        local backup_file="$BACKUP_DIR/$(basename "$file").$timestamp.backup"

        mkdir -p "$BACKUP_DIR"

        if [ -f "$file" ]; then
            cp "$file" "$backup_file"
            log_message "Created backup (fallback): $backup_file"
            echo "$backup_file"
        fi
    fi
}

# Show help
show_help() {
    echo ""
    echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
    echo -e "${BLUE}  Learning Management Tool${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
    echo ""
    echo "Usage: ./lib/learning.sh <subcommand>"
    echo ""
    echo "Subcommands:"
    echo "  capture      - Capture a new learning to progress.txt"
    echo "  review       - Review and approve/reject learnings"
    echo "  apply        - Apply approved learnings to SKILL.md/AGENTS.md files"
    echo "  consolidate  - Consolidate and archive old learnings"
    echo "  --help, -h   - Show this help message"
    echo ""
    echo "Examples:"
    echo "  ./lib/learning.sh capture"
    echo "  ./lib/learning.sh review"
    echo "  ./lib/learning.sh apply"
    echo "  ./lib/learning.sh consolidate"
    echo ""
}

# ============================================================================
# CAPTURE SUBCOMMAND
# ============================================================================
cmd_capture() {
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
    TEMP_FILES+=("$TEMP_FILE")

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
}

# ============================================================================
# REVIEW SUBCOMMAND
# ============================================================================
cmd_review() {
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

    # Function to extract pending learnings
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
        exit 0
    fi

    # Count pending learnings
    PENDING_COUNT=$(echo "$PENDING" | grep -c "ENTRY_START" || echo "0")
    echo -e "${CYAN}Found $PENDING_COUNT pending learning(s) to review${NC}"
    echo ""

    # Process each pending learning
    TEMP_FILE=$(mktemp)
    TEMP_FILES+=("$TEMP_FILE")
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
        echo "  - Run './lib/learning.sh apply' to apply approved learnings to SKILL.md/AGENTS.md files"
        echo ""
    else
        rm "$TEMP_FILE"
        echo -e "${YELLOW}No changes made${NC}"
        echo ""
    fi
}

# ============================================================================
# APPLY SUBCOMMAND
# ============================================================================
cmd_apply() {
    APPLIED_COUNT=0
    SKIPPED_COUNT=0

    echo ""
    echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
    echo -e "${BLUE}          Apply Approved Learnings to Skills              ${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
    echo ""

    log_message "=== Starting apply learnings ==="

    # Ensure required files exist
    if [ ! -f "$PROGRESS_FILE" ]; then
        echo -e "${RED}Error: progress.txt not found${NC}"
        exit 1
    fi

    # Create directories if they don't exist
    mkdir -p "$LOG_DIR"
    mkdir -p "$BACKUP_DIR"

    # Function to extract approved learnings
    extract_approved_learnings() {
        local temp_file=$(mktemp)
        TEMP_FILES+=("$temp_file")
        local in_approved_entry=0
        local current_entry=""
        local story_id=""
        local story_title=""

        while IFS= read -r line; do
            # Check if this is a story header with [APPROVED] tag (but not [APPLIED])
            if echo "$line" | grep -q "^## \[US-[0-9]\+.*\] - .* \[APPROVED\]" && ! echo "$line" | grep -q "\[APPLIED\]"; then
                # Save previous entry if exists
                if [ $in_approved_entry -eq 1 ] && [ -n "$current_entry" ]; then
                    echo "---ENTRY-START---" >> "$temp_file"
                    echo "STORY_ID: $story_id" >> "$temp_file"
                    echo "STORY_TITLE: $story_title" >> "$temp_file"
                    echo "$current_entry" >> "$temp_file"
                    echo "---ENTRY-END---" >> "$temp_file"
                fi

                # Extract story ID and title
                story_id=$(echo "$line" | sed -n 's/^## \[\(US-[0-9]\+[a-z]*\)\].*/\1/p' || echo "")
                story_title=$(echo "$line" | sed -n 's/^## \[US-[0-9]\+[a-z]*\] - \(.*\) \[APPROVED\]/\1/p' || echo "")
                in_approved_entry=1
                current_entry=""
            elif echo "$line" | grep -q "^## \[US-"; then
                # Different story header - save previous and reset
                if [ $in_approved_entry -eq 1 ] && [ -n "$current_entry" ]; then
                    echo "---ENTRY-START---" >> "$temp_file"
                    echo "STORY_ID: $story_id" >> "$temp_file"
                    echo "STORY_TITLE: $story_title" >> "$temp_file"
                    echo "$current_entry" >> "$temp_file"
                    echo "---ENTRY-END---" >> "$temp_file"
                fi
                in_approved_entry=0
                current_entry=""
            elif [ $in_approved_entry -eq 1 ]; then
                # Accumulate entry content
                current_entry="${current_entry}${line}
"
            fi
        done < "$PROGRESS_FILE"

        # Save last entry if exists
        if [ $in_approved_entry -eq 1 ] && [ -n "$current_entry" ]; then
            echo "---ENTRY-START---" >> "$temp_file"
            echo "STORY_ID: $story_id" >> "$temp_file"
            echo "STORY_TITLE: $story_title" >> "$temp_file"
            echo "$current_entry" >> "$temp_file"
            echo "---ENTRY-END---" >> "$temp_file"
        fi

        echo "$temp_file"
    }

    # Function to suggest which file to update
    suggest_target_file() {
        local learning_content="$1"
        local suggestions=""

        # Check for skill-related keywords
        if echo "$learning_content" | grep -qi "skill\|claudeception\|agent-browser\|compound-engineering\|react\|interview\|prd\|architecture\|edge-case"; then
            # Extract specific skill name if mentioned
            if echo "$learning_content" | grep -qi "claudeception"; then
                suggestions="${suggestions}skills/claudeception/SKILL.md "
            fi
            if echo "$learning_content" | grep -qi "agent-browser\|browser automation"; then
                suggestions="${suggestions}skills/agent-browser/SKILL.md "
            fi
            if echo "$learning_content" | grep -qi "compound-engineering\|compound engineering"; then
                suggestions="${suggestions}skills/compound-engineering/SKILL.md "
            fi
        fi

        # Check for general architectural patterns
        if echo "$learning_content" | grep -qi "architecture\|pattern\|code organization\|project structure"; then
            suggestions="${suggestions}AGENTS.md "
        fi

        # Check for directory-specific patterns
        if echo "$learning_content" | grep -qi "lib/\|helper script"; then
            suggestions="${suggestions}lib/AGENTS.md "
        fi

        if [ -z "$suggestions" ]; then
            suggestions="AGENTS.md"
        fi

        echo "$suggestions"
    }

    # Function to mark a learning as applied
    mark_as_applied() {
        local story_id="$1"
        local temp_file=$(mktemp)
        TEMP_FILES+=("$temp_file")

        # Create backup using centralized backup script
        if "$BACKUP_SCRIPT" backup "$PROGRESS_FILE" "mark-applied" > /dev/null 2>&1; then
            log_message "Created backup before marking $story_id as applied"
        fi

        # Add [APPLIED] tag to the story header
        while IFS= read -r line; do
            if echo "$line" | grep -q "^## \[$story_id\].*\[APPROVED\]" && ! echo "$line" | grep -q "\[APPLIED\]"; then
                # Add [APPLIED] tag
                echo "$line [APPLIED]" >> "$temp_file"
            else
                echo "$line" >> "$temp_file"
            fi
        done < "$PROGRESS_FILE"

        mv "$temp_file" "$PROGRESS_FILE"

        # Validate after modification
        if ! "$BACKUP_SCRIPT" validate "$PROGRESS_FILE" > /dev/null 2>&1; then
            log_message "WARNING: progress.txt validation failed after marking $story_id"
        fi

        log_message "Marked $story_id as [APPLIED] in progress.txt"
    }

    # Function to interactively apply a learning
    apply_learning_interactive() {
        local story_id="$1"
        local story_title="$2"
        local learning_content="$3"

        echo ""
        echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
        echo -e "${BLUE}Learning from: [$story_id] - $story_title${NC}"
        echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
        echo ""
        echo "$learning_content" | head -30
        if [ $(echo "$learning_content" | wc -l) -gt 30 ]; then
            echo "... (content truncated, see progress.txt for full learning)"
        fi
        echo ""

        # Suggest target files
        local suggested_files=$(suggest_target_file "$learning_content")
        echo -e "${YELLOW}Suggested files to update: $suggested_files${NC}"
        echo ""

        echo "What would you like to do?"
        echo "  (a) Apply to a file"
        echo "  (s) Skip this learning"
        echo "  (q) Quit and save progress"
        echo ""
        echo -n "Your choice: "
        read -r choice

        case "$choice" in
            a|A)
                echo ""
                echo -n "Enter file path (or press Enter for AGENTS.md): "
                read -r target_file

                if [ -z "$target_file" ]; then
                    target_file="AGENTS.md"
                fi

                # Create backup
                if [ -f "$target_file" ]; then
                    local backup_file=$(create_backup "$target_file")
                    echo -e "${GREEN}Created backup: $backup_file${NC}"
                else
                    echo -e "${YELLOW}File doesn't exist yet: $target_file${NC}"
                    echo -n "Create it? (y/n): "
                    read -r create_choice
                    if [ "$create_choice" != "y" ] && [ "$create_choice" != "Y" ]; then
                        echo "Skipping..."
                        SKIPPED_COUNT=$((SKIPPED_COUNT + 1))
                        return 0
                    fi

                    # Create directory if needed
                    local dir_path=$(dirname "$target_file")
                    mkdir -p "$dir_path"

                    # Create basic file structure
                    if echo "$target_file" | grep -q "AGENTS.md"; then
                        echo "# Agent Memory - $(basename $(dirname "$target_file"))" > "$target_file"
                        echo "" >> "$target_file"
                        echo "## Patterns" >> "$target_file"
                        echo "" >> "$target_file"
                    elif echo "$target_file" | grep -q "SKILL.md"; then
                        echo "# $(basename $(dirname "$target_file")) Skill" > "$target_file"
                        echo "" >> "$target_file"
                    fi
                fi

                # Append learning to file
                echo "" >> "$target_file"
                echo "## Learning from $story_id" >> "$target_file"
                echo "" >> "$target_file"
                echo "$learning_content" >> "$target_file"
                echo "" >> "$target_file"

                log_message "Applied learning from $story_id to $target_file"
                echo -e "${GREEN}✓ Applied learning to $target_file${NC}"

                # Mark as applied in progress.txt
                mark_as_applied "$story_id"

                APPLIED_COUNT=$((APPLIED_COUNT + 1))
                ;;
            s|S)
                echo "Skipping this learning..."
                SKIPPED_COUNT=$((SKIPPED_COUNT + 1))
                ;;
            q|Q)
                echo ""
                echo -e "${YELLOW}Quitting... Progress has been saved.${NC}"
                return 1
                ;;
            *)
                echo "Invalid choice. Skipping..."
                SKIPPED_COUNT=$((SKIPPED_COUNT + 1))
                ;;
        esac

        return 0
    }

    # Extract approved learnings
    echo "Extracting approved learnings from progress.txt..."
    local entries_file=$(extract_approved_learnings)

    # Count entries
    local entry_count=$(grep "---ENTRY-START---" "$entries_file" 2>/dev/null | wc -l | tr -d ' ' || echo "0")

    if [ "$entry_count" -eq 0 ]; then
        echo ""
        echo -e "${YELLOW}No approved learnings found to apply.${NC}"
        echo ""
        echo "To approve learnings, run: ./lib/learning.sh review"
        echo ""
        rm "$entries_file"
        exit 0
    fi

    echo -e "${GREEN}Found $entry_count approved learning(s) to process.${NC}"
    echo ""

    # Process each entry
    local in_entry=0
    local story_id=""
    local story_title=""
    local entry_content=""

    while IFS= read -r line; do
        if [ "$line" = "---ENTRY-START---" ]; then
            in_entry=1
            story_id=""
            story_title=""
            entry_content=""
        elif [ "$line" = "---ENTRY-END---" ]; then
            in_entry=0
            # Process this entry
            if ! apply_learning_interactive "$story_id" "$story_title" "$entry_content"; then
                # User chose to quit
                break
            fi
        elif [ $in_entry -eq 1 ]; then
            if echo "$line" | grep -q "^STORY_ID: "; then
                story_id=$(echo "$line" | sed 's/^STORY_ID: //')
            elif echo "$line" | grep -q "^STORY_TITLE: "; then
                story_title=$(echo "$line" | sed 's/^STORY_TITLE: //')
            else
                entry_content="${entry_content}${line}
"
            fi
        fi
    done < "$entries_file"

    # Cleanup
    rm "$entries_file"

    # Summary
    echo ""
    echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
    echo -e "${GREEN}Summary:${NC}"
    echo -e "  Applied:  $APPLIED_COUNT"
    echo -e "  Skipped:  $SKIPPED_COUNT"
    echo ""
    echo "Backups saved in: $BACKUP_DIR/"
    echo "Change log: $LOG_FILE"
    echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
    echo ""

    log_message "=== Completed: $APPLIED_COUNT applied, $SKIPPED_COUNT skipped ==="
}

# ============================================================================
# CONSOLIDATE SUBCOMMAND
# ============================================================================
cmd_consolidate() {
    # Thresholds
    KEEP_DAYS=30
    KEEP_ENTRIES=20

    echo ""
    echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
    echo -e "${BLUE}          Progress Consolidation Tool                      ${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
    echo ""

    log_message "=== Starting progress consolidation ==="

    # Check if progress.txt exists
    if [ ! -f "$PROGRESS_FILE" ]; then
        echo -e "${RED}✗ Error: progress.txt not found${NC}"
        log_message "ERROR: progress.txt not found"
        exit 1
    fi

    # Show current file stats
    file_size=$(du -h "$PROGRESS_FILE" | cut -f1)
    line_count=$(wc -l < "$PROGRESS_FILE" | tr -d ' ')
    entry_count=$(grep -c "^## \[US-" "$PROGRESS_FILE" 2>/dev/null) || entry_count=0

    echo -e "${CYAN}Current Progress File Stats:${NC}"
    echo "  Size: $file_size"
    echo "  Lines: $line_count"
    echo "  Story entries: $entry_count"
    echo ""

    # Count [APPLIED] entries that can be archived
    applied_count=$(grep -c "\[APPLIED\]" "$PROGRESS_FILE" 2>/dev/null) || applied_count=0

    echo -e "${CYAN}Found $applied_count applied learning(s) that can be archived${NC}"
    echo ""

    if [ "$applied_count" -eq 0 ]; then
        echo -e "${YELLOW}No applied learnings to archive yet.${NC}"
        echo ""
        echo "The consolidation process works best after you've:"
        echo "  1. Reviewed learnings: ./lib/learning.sh review"
        echo "  2. Applied learnings: ./lib/learning.sh apply"
        echo ""
        echo "Alternatively, you can archive old entries by date (last $KEEP_DAYS days)."
        echo ""
        echo -n "Would you like to archive entries older than $KEEP_DAYS days? (y/n): "
        read -r archive_old

        if [ "$archive_old" != "y" ] && [ "$archive_old" != "Y" ]; then
            echo "Exiting without changes."
            exit 0
        fi

        ARCHIVE_BY_DATE=1
    else
        ARCHIVE_BY_DATE=0
    fi

    # Confirm consolidation
    echo -e "${YELLOW}This will:${NC}"
    if [ $ARCHIVE_BY_DATE -eq 1 ]; then
        echo "  • Archive entries older than $KEEP_DAYS days to progress-archive.txt"
        echo "  • Keep the last $KEEP_ENTRIES entries regardless of date"
    else
        echo "  • Archive [APPLIED] learnings to progress-archive.txt"
        echo "  • Keep [APPROVED] and unapplied learnings in progress.txt"
    fi
    echo "  • Create a backup before making changes"
    echo "  • Preserve the Codebase Patterns section"
    echo ""
    echo -n "Continue? (y/n): "
    read -r confirm

    if [ "$confirm" != "y" ] && [ "$confirm" != "Y" ]; then
        echo "Consolidation cancelled."
        exit 0
    fi

    echo ""
    echo "Creating backups..."

    # Create backups
    backup_progress=$(create_backup "$PROGRESS_FILE")
    echo -e "${GREEN}✓ Backed up progress.txt to: $backup_progress${NC}"

    if [ -f "$ARCHIVE_FILE" ]; then
        backup_archive=$(create_backup "$ARCHIVE_FILE")
        echo -e "${GREEN}✓ Backed up progress-archive.txt to: $backup_archive${NC}"
    fi

    echo ""

    # Extract the Codebase Patterns section
    temp_patterns=$(mktemp)
    TEMP_FILES+=("$temp_patterns")
    temp_entries=$(mktemp)
    TEMP_FILES+=("$temp_entries")
    temp_archive=$(mktemp)
    TEMP_FILES+=("$temp_archive")

    # Extract patterns section
    in_patterns=1
    while IFS= read -r line; do
        if echo "$line" | grep -q "^## Iteration History"; then
            in_patterns=0
        fi

        if [ $in_patterns -eq 1 ]; then
            echo "$line" >> "$temp_patterns"
        fi
    done < "$PROGRESS_FILE"

    # Process entries based on consolidation mode
    if [ $ARCHIVE_BY_DATE -eq 1 ]; then
        # Archive by date
        echo "Archiving entries older than $KEEP_DAYS days..."

        cutoff_date=$(date -v-${KEEP_DAYS}d '+%Y-%m-%d' 2>/dev/null || date -d "$KEEP_DAYS days ago" '+%Y-%m-%d' 2>/dev/null)

        in_entry=0
        entry_buffer=""
        entry_date=""
        entry_count=0
        keep_count=0
        archive_count=0

        # First pass: count total entries
        total_entries=$(grep -c "^## \[US-" "$PROGRESS_FILE" || echo "0")

        while IFS= read -r line; do
            if echo "$line" | grep -q "^## \[US-"; then
                # Save previous entry if exists
                if [ $in_entry -eq 1 ]; then
                    entry_count=$((entry_count + 1))

                    # Keep last KEEP_ENTRIES regardless of date
                    entries_from_end=$((total_entries - entry_count + 1))

                    if [ $entries_from_end -le $KEEP_ENTRIES ] || [ "$entry_date" \> "$cutoff_date" ] || [ -z "$entry_date" ]; then
                        echo "$entry_buffer" >> "$temp_entries"
                        keep_count=$((keep_count + 1))
                    else
                        echo "$entry_buffer" >> "$temp_archive"
                        archive_count=$((archive_count + 1))
                    fi
                fi

                # Start new entry
                entry_buffer="$line"$'\n'
                entry_date=""
                in_entry=1
            elif [ $in_entry -eq 1 ]; then
                entry_buffer="${entry_buffer}${line}"$'\n'

                # Extract date from "**Date**: YYYY-MM-DD" line
                if echo "$line" | grep -q "^\*\*Date\*\*:"; then
                    entry_date=$(echo "$line" | sed -n 's/^\*\*Date\*\*: \([0-9]\{4\}-[0-9]\{2\}-[0-9]\{2\}\).*/\1/p')
                fi
            fi
        done < <(grep -A 9999 "^## Iteration History" "$PROGRESS_FILE")

        # Save last entry
        if [ $in_entry -eq 1 ]; then
            entry_count=$((entry_count + 1))
            entries_from_end=$((total_entries - entry_count + 1))

            if [ $entries_from_end -le $KEEP_ENTRIES ] || [ "$entry_date" \> "$cutoff_date" ] || [ -z "$entry_date" ]; then
                echo "$entry_buffer" >> "$temp_entries"
                keep_count=$((keep_count + 1))
            else
                echo "$entry_buffer" >> "$temp_archive"
                archive_count=$((archive_count + 1))
            fi
        fi

        echo -e "${GREEN}✓ Keeping $keep_count recent entries${NC}"
        echo -e "${CYAN}✓ Archiving $archive_count old entries${NC}"

    else
        # Archive by [APPLIED] status
        echo "Archiving [APPLIED] learnings..."

        in_entry=0
        entry_buffer=""
        is_applied=0
        keep_count=0
        archive_count=0

        while IFS= read -r line; do
            if echo "$line" | grep -q "^## \[US-"; then
                # Save previous entry if exists
                if [ $in_entry -eq 1 ]; then
                    if [ $is_applied -eq 1 ]; then
                        echo "$entry_buffer" >> "$temp_archive"
                        archive_count=$((archive_count + 1))
                    else
                        echo "$entry_buffer" >> "$temp_entries"
                        keep_count=$((keep_count + 1))
                    fi
                fi

                # Start new entry
                entry_buffer="$line"$'\n'
                in_entry=1

                # Check if this entry is [APPLIED]
                if echo "$line" | grep -q "\[APPLIED\]"; then
                    is_applied=1
                else
                    is_applied=0
                fi
            elif [ $in_entry -eq 1 ]; then
                entry_buffer="${entry_buffer}${line}"$'\n'
            fi
        done < <(grep -A 9999 "^## Iteration History" "$PROGRESS_FILE")

        # Save last entry
        if [ $in_entry -eq 1 ]; then
            if [ $is_applied -eq 1 ]; then
                echo "$entry_buffer" >> "$temp_archive"
                archive_count=$((archive_count + 1))
            else
                echo "$entry_buffer" >> "$temp_entries"
                keep_count=$((keep_count + 1))
            fi
        fi

        echo -e "${GREEN}✓ Keeping $keep_count active entries${NC}"
        echo -e "${CYAN}✓ Archiving $archive_count applied entries${NC}"
    fi

    echo ""

    # Build new progress.txt
    {
        cat "$temp_patterns"
        echo "## Iteration History"
        echo ""
        cat "$temp_entries"
    } > "$PROGRESS_FILE"

    log_message "Consolidated progress.txt: kept $keep_count entries, archived $archive_count entries"

    # Update archive file
    if [ $archive_count -gt 0 ]; then
        if [ -f "$ARCHIVE_FILE" ]; then
            # Append to existing archive
            echo "" >> "$ARCHIVE_FILE"
            echo "# Archive created: $(date '+%Y-%m-%d %H:%M:%S')" >> "$ARCHIVE_FILE"
            echo "" >> "$ARCHIVE_FILE"
            cat "$temp_archive" >> "$ARCHIVE_FILE"
            echo -e "${GREEN}✓ Updated progress-archive.txt${NC}"
        else
            # Create new archive
            {
                echo "# Progress Archive"
                echo ""
                echo "This file contains archived learnings from progress.txt."
                echo "Archived on: $(date '+%Y-%m-%d %H:%M:%S')"
                echo ""
                echo "---"
                echo ""
                cat "$temp_archive"
            } > "$ARCHIVE_FILE"
            echo -e "${GREEN}✓ Created progress-archive.txt${NC}"
        fi

        log_message "Updated archive file: $ARCHIVE_FILE"
    fi

    # Cleanup temp files
    rm -f "$temp_patterns" "$temp_entries" "$temp_archive"

    # Validate consolidated progress.txt
    echo ""
    echo "Validating consolidated progress.txt..."
    if [ -f "$BACKUP_SCRIPT" ] && "$BACKUP_SCRIPT" validate "$PROGRESS_FILE" > /dev/null 2>&1; then
        echo -e "${GREEN}✓ Validation passed${NC}"
        log_message "Validation passed after consolidation"
    else
        echo -e "${YELLOW}⚠ Validation warning - file may have minor formatting issues${NC}"
        log_message "WARNING: Validation failed after consolidation"
    fi

    # Show new file stats
    new_size=$(du -h "$PROGRESS_FILE" | cut -f1)
    new_line_count=$(wc -l < "$PROGRESS_FILE" | tr -d ' ')

    echo ""
    echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
    echo -e "${GREEN}Consolidation Complete!${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
    echo ""
    echo "Before: $file_size ($line_count lines)"
    echo "After:  $new_size ($new_line_count lines)"
    echo ""
    echo "Backups saved in: $BACKUP_DIR/"
    echo "Log file: $LOG_FILE"

    if [ -f "$ARCHIVE_FILE" ]; then
        echo "Archive: $ARCHIVE_FILE"
    fi

    echo ""

    log_message "=== Consolidation completed successfully ==="
}

# ============================================================================
# MAIN COMMAND DISPATCH
# ============================================================================

# Check for subcommand
if [ $# -eq 0 ]; then
    show_help
    exit 1
fi

SUBCOMMAND="$1"
shift

case "$SUBCOMMAND" in
    capture)
        cmd_capture "$@"
        ;;
    review)
        cmd_review "$@"
        ;;
    apply)
        cmd_apply "$@"
        ;;
    consolidate)
        cmd_consolidate "$@"
        ;;
    --help|-h|help)
        show_help
        ;;
    *)
        echo -e "${RED}Error: Unknown subcommand '$SUBCOMMAND'${NC}"
        echo ""
        show_help
        exit 1
        ;;
esac
