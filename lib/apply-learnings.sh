#!/bin/bash
# apply-learnings.sh - Apply approved learnings to SKILL.md and AGENTS.md files
# Part of US-006c: Apply Approved Updates to Skills

set -e

# Get script directory and project root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# Colors for output
BLUE='\033[0;34m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# File paths
PROGRESS_FILE="$PROJECT_ROOT/progress.txt"
LOG_DIR="$PROJECT_ROOT/logs"
LOG_FILE="$LOG_DIR/apply-learnings.log"
BACKUP_DIR="$PROJECT_ROOT/.backups"
BACKUP_SCRIPT="$SCRIPT_DIR/progress-backup.sh"

# Counters
APPLIED_COUNT=0
SKIPPED_COUNT=0

# Ensure required files exist
if [ ! -f "$PROGRESS_FILE" ]; then
    echo -e "${RED}Error: progress.txt not found${NC}"
    exit 1
fi

# Create directories if they don't exist
mkdir -p "$LOG_DIR"
mkdir -p "$BACKUP_DIR"

# Function to log with timestamp
log_message() {
    local message="$1"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo "[$timestamp] $message" >> "$LOG_FILE"
}

# Function to create backup of a file
create_backup() {
    local file="$1"
    local timestamp=$(date '+%Y%m%d_%H%M%S')
    local backup_file="$BACKUP_DIR/$(basename "$file").$timestamp.backup"

    if [ -f "$file" ]; then
        cp "$file" "$backup_file"
        log_message "Created backup: $backup_file"
        echo "$backup_file"
    fi
}

# Function to extract approved learnings from progress.txt
extract_approved_learnings() {
    local temp_file=$(mktemp)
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
            story_id=$(echo "$line" | sed -n 's/^## \[\(US-[0-9]\+[a-z]*\)\].*/\1/p')
            story_title=$(echo "$line" | sed -n 's/^## \[US-[0-9]\+[a-z]*\] - \(.*\) \[APPROVED\]/\1/p')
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

# Function to suggest which file to update based on learning content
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

# Function to mark a learning as applied in progress.txt
mark_as_applied() {
    local story_id="$1"
    local temp_file=$(mktemp)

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

# Main execution
main() {
    echo ""
    echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
    echo -e "${BLUE}          Apply Approved Learnings to Skills              ${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
    echo ""

    log_message "=== Starting apply-learnings.sh ==="

    # Extract approved learnings
    echo "Extracting approved learnings from progress.txt..."
    local entries_file=$(extract_approved_learnings)

    # Count entries
    local entry_count=$(grep "---ENTRY-START---" "$entries_file" 2>/dev/null | wc -l | tr -d ' ')

    if [ "$entry_count" -eq 0 ]; then
        echo ""
        echo -e "${YELLOW}No approved learnings found to apply.${NC}"
        echo ""
        echo "To approve learnings, run: ./lib/review-learnings.sh"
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

main "$@"
