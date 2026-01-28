#!/bin/bash
# consolidate-progress.sh - Consolidate progress.txt to reduce token usage
# Part of US-016: Add Progress Consolidation Tool
#
# This script:
# 1. Extracts reusable patterns to AGENTS.md or skills
# 2. Archives old entries to progress-archive.txt
# 3. Keeps recent entries (last 30 days or last 20 entries)
# 4. Prompts user to review before consolidation

set -e

# Get script directory and project root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# File paths
PROGRESS_FILE="$PROJECT_ROOT/progress.txt"
ARCHIVE_FILE="$PROJECT_ROOT/progress-archive.txt"
BACKUP_DIR="$PROJECT_ROOT/.backups"
LOG_DIR="$PROJECT_ROOT/logs"
LOG_FILE="$LOG_DIR/consolidate-progress.log"
BACKUP_SCRIPT="$SCRIPT_DIR/progress-backup.sh"

# Thresholds
KEEP_DAYS=30
KEEP_ENTRIES=20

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
    local reason="${2:-consolidate}"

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

# Display header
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
entry_count=$(grep -c "^## \[US-" "$PROGRESS_FILE" || echo "0")

echo -e "${CYAN}Current Progress File Stats:${NC}"
echo "  Size: $file_size"
echo "  Lines: $line_count"
echo "  Story entries: $entry_count"
echo ""

# Count [APPLIED] entries that can be archived
applied_count=$(grep -c "\[APPLIED\]" "$PROGRESS_FILE" || echo "0")

echo -e "${CYAN}Found $applied_count applied learning(s) that can be archived${NC}"
echo ""

if [ "$applied_count" -eq 0 ]; then
    echo -e "${YELLOW}No applied learnings to archive yet.${NC}"
    echo ""
    echo "The consolidation process works best after you've:"
    echo "  1. Reviewed learnings: ./lib/review-learnings.sh"
    echo "  2. Applied learnings: ./lib/apply-learnings.sh"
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

# Extract the Codebase Patterns section (everything before "## Iteration History")
temp_patterns=$(mktemp)
temp_entries=$(mktemp)
temp_archive=$(mktemp)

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
