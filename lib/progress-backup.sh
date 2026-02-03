#!/bin/bash
# progress-backup.sh - Centralized backup management for progress.txt
# Part of US-029: Handle Progress File Corruption and Recovery
#
# This script provides:
# - Automatic backups with rotation (keep last 5)
# - Corruption detection
# - Backup restoration
# - Validation of markdown format

set -euo pipefail

# Get script directory and project root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# File paths
PROGRESS_FILE="$PROJECT_ROOT/progress.txt"
BACKUP_DIR="$PROJECT_ROOT/.backups"
LOG_DIR="$PROJECT_ROOT/logs"
LOG_FILE="$LOG_DIR/progress-backup.log"

# Configuration
MAX_BACKUPS=5
LOCK_FILE="/var/tmp/progress-backup.lock"

# Colors for output
BLUE='\033[0;34m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Logging function
log_message() {
    local message="$1"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    mkdir -p "$LOG_DIR"
    echo "[$timestamp] $message" >> "$LOG_FILE"
}

# Validate markdown format of progress.txt
validate_progress_format() {
    local file="$1"
    local errors=0
    local error_messages=""

    if [ ! -f "$file" ]; then
        echo "File does not exist: $file"
        return 1
    fi

    # Check if file is valid UTF-8
    if ! iconv -f UTF-8 -t UTF-8 "$file" > /dev/null 2>&1; then
        error_messages="${error_messages}\n- File has invalid UTF-8 encoding"
        errors=$((errors + 1))
    fi

    # Check for required sections
    if ! grep -q "^# Progress Log" "$file"; then
        error_messages="${error_messages}\n- Missing '# Progress Log' header"
        errors=$((errors + 1))
    fi

    if ! grep -q "^## Codebase Patterns" "$file"; then
        error_messages="${error_messages}\n- Missing '## Codebase Patterns' section"
        errors=$((errors + 1))
    fi

    if ! grep -q "^## Iteration History" "$file"; then
        error_messages="${error_messages}\n- Missing '## Iteration History' section"
        errors=$((errors + 1))
    fi

    # Check for malformed story entries (should start with ## [US-XXX])
    local malformed_entries=$(grep "^## \[US-" "$file" | grep -v "^## \[US-[0-9]\+[a-z]*\]" || true)
    if [ -n "$malformed_entries" ]; then
        error_messages="${error_messages}\n- Malformed story entries found"
        errors=$((errors + 1))
    fi

    # Check if file ends with newline
    if [ -n "$(tail -c 1 "$file")" ]; then
        error_messages="${error_messages}\n- File does not end with newline"
        errors=$((errors + 1))
    fi

    if [ $errors -gt 0 ]; then
        echo "Validation failed with $errors error(s):$error_messages"
        return 1
    fi

    return 0
}

# Detect corruption in progress.txt
detect_corruption() {
    local file="$1"

    if [ ! -f "$file" ]; then
        echo "missing"
        return 1
    fi

    # Check if file is empty
    if [ ! -s "$file" ]; then
        echo "empty"
        return 1
    fi

    # Check if file is readable
    if [ ! -r "$file" ]; then
        echo "unreadable"
        return 1
    fi

    # Validate format
    local validation_result
    validation_result=$(validate_progress_format "$file" 2>&1)
    local validation_exit=$?

    if [ $validation_exit -ne 0 ]; then
        echo "corrupted: $validation_result"
        return 1
    fi

    echo "valid"
    return 0
}

# Create backup with automatic rotation
create_backup() {
    local file="$1"
    local reason="${2:-manual}"

    if [ ! -f "$file" ]; then
        echo -e "${YELLOW}⚠ File does not exist: $file${NC}" >&2
        return 1
    fi

    mkdir -p "$BACKUP_DIR"

    # Use nanoseconds for timestamp to avoid collisions in rapid concurrent backups
    local timestamp=$(date '+%Y%m%d_%H%M%S_%N')
    local backup_file="$BACKUP_DIR/$(basename "$file").$timestamp.backup"

    # Acquire exclusive lock for backup + rotation (prevent race conditions)
    # Use file descriptor 200 for the lock
    (
        if ! flock -x -w 10 200; then
            echo -e "${RED}✗ Failed to acquire backup lock after 10 seconds${NC}" >&2
            echo -e "${YELLOW}Another backup operation may be in progress. Try again.${NC}" >&2
            return 1
        fi

        # Create the backup
        cp "$file" "$backup_file"
        log_message "Created backup: $backup_file (reason: $reason)"

        echo "$backup_file"

        # Rotate backups (keep last MAX_BACKUPS)
        rotate_backups "$(basename "$file")"

    ) 200>"$LOCK_FILE"

    return $?
}

# Rotate backups to keep only MAX_BACKUPS most recent
rotate_backups() {
    local base_name="$1"

    # List all backups for this file, sorted by timestamp (oldest first)
    local backups=($(ls -1t "$BACKUP_DIR/${base_name}".*.backup 2>/dev/null || true))
    local backup_count=${#backups[@]}

    # If we have more than MAX_BACKUPS, delete the oldest ones
    if [ $backup_count -gt $MAX_BACKUPS ]; then
        local delete_count=$((backup_count - MAX_BACKUPS))

        for ((i=$((MAX_BACKUPS)); i<$backup_count; i++)); do
            local old_backup="${backups[$i]}"
            rm -f "$old_backup"
            log_message "Rotated out old backup: $old_backup"
        done

        echo -e "${YELLOW}Rotated out $delete_count old backup(s)${NC}" >&2
    fi
}

# List available backups
list_backups() {
    local file="$1"
    local base_name=$(basename "$file")

    if [ ! -d "$BACKUP_DIR" ]; then
        echo "No backups directory found"
        return 1
    fi

    local backups=($(ls -1t "$BACKUP_DIR/${base_name}".*.backup 2>/dev/null || true))

    if [ ${#backups[@]} -eq 0 ]; then
        echo "No backups found for $base_name"
        return 1
    fi

    echo "Available backups for $base_name:"
    echo ""

    local index=1
    for backup in "${backups[@]}"; do
        local backup_name=$(basename "$backup")
        # Extract timestamp (handles both old format YYYYMMDD_HHMMSS and new format YYYYMMDD_HHMMSS_NNNNNNNNN)
        local timestamp=$(echo "$backup_name" | sed -n 's/.*\.\([0-9]\{8\}_[0-9]\{6\}\).*\.backup/\1/p')
        local formatted_date=$(echo "$timestamp" | sed 's/\([0-9]\{4\}\)\([0-9]\{2\}\)\([0-9]\{2\}\)_\([0-9]\{2\}\)\([0-9]\{2\}\)\([0-9]\{2\}\)/\1-\2-\3 \4:\5:\6/')
        local file_size=$(du -h "$backup" | cut -f1)

        echo "  $index) $formatted_date ($file_size)"
        index=$((index + 1))
    done

    echo ""
    echo "${#backups[@]} backup(s) found"

    return 0
}

# Restore from backup
restore_backup() {
    local file="$1"
    local backup_index="${2:-1}"
    local base_name=$(basename "$file")

    if [ ! -d "$BACKUP_DIR" ]; then
        echo -e "${RED}✗ No backups directory found${NC}"
        return 1
    fi

    local backups=($(ls -1t "$BACKUP_DIR/${base_name}".*.backup 2>/dev/null || true))

    if [ ${#backups[@]} -eq 0 ]; then
        echo -e "${RED}✗ No backups found${NC}"
        return 1
    fi

    if [ $backup_index -lt 1 ] || [ $backup_index -gt ${#backups[@]} ]; then
        echo -e "${RED}✗ Invalid backup index: $backup_index${NC}"
        return 1
    fi

    local backup_to_restore="${backups[$((backup_index - 1))]}"

    # Validate backup before restoring
    echo "Validating backup..."
    local corruption_status=$(detect_corruption "$backup_to_restore")

    if [ "$corruption_status" != "valid" ]; then
        echo -e "${RED}✗ Backup is corrupted: $corruption_status${NC}"
        return 1
    fi

    echo -e "${GREEN}✓ Backup is valid${NC}"
    echo ""

    # Create a backup of current file before restoring
    if [ -f "$file" ]; then
        echo "Creating safety backup of current file..."
        local safety_backup=$(create_backup "$file" "pre-restore")
        echo -e "${GREEN}✓ Safety backup created: $safety_backup${NC}"
        echo ""
    fi

    # Restore the backup
    cp "$backup_to_restore" "$file"
    log_message "Restored from backup: $backup_to_restore to $file"

    echo -e "${GREEN}✓ Successfully restored from backup${NC}"
    echo "  From: $(basename "$backup_to_restore")"
    echo "  To:   $file"

    return 0
}

# Interactive recovery mode
recovery_mode() {
    local file="$1"

    echo ""
    echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
    echo -e "${BLUE}          Progress File Recovery Mode                      ${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
    echo ""

    # Check current file status
    echo "Checking current file status..."
    local status=$(detect_corruption "$file")

    if [ "$status" = "valid" ]; then
        echo -e "${GREEN}✓ File is valid${NC}"
        echo ""
        echo "No recovery needed. File is in good shape."
        return 0
    else
        echo -e "${RED}✗ File is $status${NC}"
        echo ""
    fi

    # Show available backups
    list_backups "$file"
    echo ""

    # Ask user what to do
    echo "Recovery options:"
    echo "  1) Restore from a backup"
    echo "  2) Manually edit the file"
    echo "  3) Create new progress.txt from template"
    echo "  4) Exit without changes"
    echo ""
    echo -n "Your choice: "
    read -r choice

    case "$choice" in
        1)
            echo ""
            echo -n "Enter backup number to restore (1-5): "
            read -r backup_num

            if ! [[ "$backup_num" =~ ^[0-9]+$ ]]; then
                echo -e "${RED}✗ Invalid input${NC}"
                return 1
            fi

            restore_backup "$file" "$backup_num"
            ;;
        2)
            echo ""
            echo "Opening $file in default editor..."
            echo "Save and close the editor when done."
            echo ""

            # Detect default editor
            local editor="${EDITOR:-nano}"

            # Create a backup before manual editing
            create_backup "$file" "pre-manual-edit" > /dev/null

            $editor "$file"

            # Validate after editing
            echo ""
            echo "Validating edited file..."
            local new_status=$(detect_corruption "$file")

            if [ "$new_status" = "valid" ]; then
                echo -e "${GREEN}✓ File is now valid${NC}"
                log_message "Manual edit successful: $file"
            else
                echo -e "${YELLOW}⚠ File still has issues: $new_status${NC}"
                echo ""
                echo "You may want to run recovery mode again."
            fi
            ;;
        3)
            echo ""
            echo -e "${YELLOW}This will replace the current file with a fresh template.${NC}"
            echo -n "Are you sure? (y/n): "
            read -r confirm

            if [ "$confirm" = "y" ] || [ "$confirm" = "Y" ]; then
                # Create backup of current file
                create_backup "$file" "pre-reset" > /dev/null

                # Create fresh progress.txt
                cat > "$file" <<'EOF'
# Progress Log

Started: $(date +"%Y-%m-%d")

## Codebase Patterns

This section contains general, reusable patterns discovered during development.
Update this as you learn architectural patterns, common gotchas, and useful conventions.

### Architecture
(Patterns will be added here as development progresses)

### Testing
(Testing patterns will be added here)

### Dependencies
(Key dependencies and their usage patterns will be documented here)

---

## Iteration History

EOF
                echo -e "${GREEN}✓ Created fresh progress.txt${NC}"
                log_message "Created fresh progress.txt from template"
            else
                echo "Cancelled."
            fi
            ;;
        4)
            echo "Exiting without changes."
            return 0
            ;;
        *)
            echo -e "${RED}✗ Invalid choice${NC}"
            return 1
            ;;
    esac

    return 0
}

# Main command dispatcher
main() {
    local command="${1:-help}"
    shift || true

    case "$command" in
        backup)
            local file="${1:-$PROGRESS_FILE}"
            local reason="${2:-manual}"
            create_backup "$file" "$reason"
            ;;
        validate)
            local file="${1:-$PROGRESS_FILE}"
            echo "Validating $file..."
            if validate_progress_format "$file"; then
                echo -e "${GREEN}✓ File is valid${NC}"
                exit 0
            else
                echo -e "${RED}✗ Validation failed${NC}"
                exit 1
            fi
            ;;
        detect)
            local file="${1:-$PROGRESS_FILE}"
            local status=$(detect_corruption "$file")
            echo "Status: $status"
            [ "$status" = "valid" ] && exit 0 || exit 1
            ;;
        list)
            local file="${1:-$PROGRESS_FILE}"
            list_backups "$file"
            ;;
        restore)
            local file="${1:-$PROGRESS_FILE}"
            local backup_index="${2:-1}"
            restore_backup "$file" "$backup_index"
            ;;
        recover)
            local file="${1:-$PROGRESS_FILE}"
            recovery_mode "$file"
            ;;
        rotate)
            local file="${1:-$PROGRESS_FILE}"
            rotate_backups "$(basename "$file")"
            echo -e "${GREEN}✓ Backup rotation complete${NC}"
            ;;
        help|*)
            cat <<'HELP'
progress-backup.sh - Progress file backup and recovery utility

Usage: ./lib/progress-backup.sh <command> [options]

Commands:
  backup [file] [reason]  Create a backup (default: progress.txt)
  validate [file]         Validate markdown format
  detect [file]           Detect corruption
  list [file]             List available backups
  restore [file] [index]  Restore from backup (index: 1-5)
  recover [file]          Interactive recovery mode
  rotate [file]           Manually rotate old backups
  help                    Show this help message

Examples:
  ./lib/progress-backup.sh backup
  ./lib/progress-backup.sh validate
  ./lib/progress-backup.sh list
  ./lib/progress-backup.sh restore progress.txt 1
  ./lib/progress-backup.sh recover

The script maintains up to 5 backups automatically.
Backups are stored in .backups/ directory.

HELP
            ;;
    esac
}

# Run main if script is executed directly
if [ "${BASH_SOURCE[0]}" = "${0}" ]; then
    main "$@"
fi
