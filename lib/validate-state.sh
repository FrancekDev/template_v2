#!/bin/bash

# State File Validation and Recovery Library
# Provides validation, backup, and recovery functions for workflow state files

set -euo pipefail

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Get project root - use parent script's variables if already set
if [ -z "$STATE_FILE" ] || [ -z "$CONFIG_FILE" ]; then
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
    STATE_FILE="${STATE_FILE:-$PROJECT_ROOT/.workflow-state}"
    CONFIG_FILE="${CONFIG_FILE:-$PROJECT_ROOT/.template-config}"
    BACKUP_DIR="${BACKUP_DIR:-$PROJECT_ROOT/.backups}"
else
    # Extract project root from existing STATE_FILE path
    PROJECT_ROOT="$(dirname "$STATE_FILE")"
    BACKUP_DIR="${BACKUP_DIR:-$PROJECT_ROOT/.backups}"
fi

# Ensure backup directory exists
mkdir -p "$BACKUP_DIR"

# Validate workflow state file
# Returns 0 if valid, 1 if invalid
validate_workflow_state() {
    local state_file="${1:-$STATE_FILE}"

    # Check if file exists
    if [ ! -f "$state_file" ]; then
        return 0  # Missing file is OK - will default to 0
    fi

    # Check if file is readable
    if [ ! -r "$state_file" ]; then
        echo -e "${RED}Error: Cannot read $state_file (permission denied)${NC}" >&2
        return 1
    fi

    # Read content
    local content
    content=$(cat "$state_file" 2>/dev/null)

    # Check if empty
    if [ -z "$content" ]; then
        echo -e "${RED}Error: $state_file is empty${NC}" >&2
        return 1
    fi

    # Check if numeric
    if ! [[ "$content" =~ ^[0-9]+$ ]]; then
        echo -e "${RED}Error: $state_file contains non-numeric value: '$content'${NC}" >&2
        return 1
    fi

    # Check if in valid range (0-6)
    if [ "$content" -lt 0 ] || [ "$content" -gt 6 ]; then
        echo -e "${RED}Error: $state_file contains out-of-range value: $content (must be 0-6)${NC}" >&2
        return 1
    fi

    return 0
}

# Validate template config file
# Returns 0 if valid, 1 if invalid
validate_template_config() {
    local config_file="${1:-$CONFIG_FILE}"

    # Check if file exists
    if [ ! -f "$config_file" ]; then
        return 0  # Missing file is OK - will prompt for config
    fi

    # Check if file is readable
    if [ ! -r "$config_file" ]; then
        echo -e "${RED}Error: Cannot read $config_file (permission denied)${NC}" >&2
        return 1
    fi

    # Check if file has content
    if [ ! -s "$config_file" ]; then
        echo -e "${RED}Error: $config_file is empty${NC}" >&2
        return 1
    fi

    # Validate format - should have TECH_STACK and PROJECT_NAME
    local tech_stack
    local project_name

    tech_stack=$(grep "^TECH_STACK=" "$config_file" 2>/dev/null | cut -d'=' -f2)
    project_name=$(grep "^PROJECT_NAME=" "$config_file" 2>/dev/null | cut -d'=' -f2)

    if [ -z "$tech_stack" ]; then
        echo -e "${RED}Error: $config_file is missing TECH_STACK value${NC}" >&2
        return 1
    fi

    # PROJECT_NAME is optional but if present should not be empty
    local has_project_name
    has_project_name=$(grep "^PROJECT_NAME=" "$config_file" 2>/dev/null)
    if [ -n "$has_project_name" ] && [ -z "$project_name" ]; then
        echo -e "${YELLOW}Warning: $config_file has empty PROJECT_NAME${NC}" >&2
    fi

    # Validate tech stack is one of the known values
    case "$tech_stack" in
        nodejs|python|react|go|documentation|research|agnostic)
            return 0
            ;;
        *)
            echo -e "${YELLOW}Warning: Unknown tech stack '$tech_stack' in $config_file${NC}" >&2
            echo -e "${YELLOW}Known values: nodejs, python, react, go, documentation, research, agnostic${NC}" >&2
            return 0  # Warning only, not an error
            ;;
    esac
}

# Create backup of state files
# Returns 0 on success, 1 on failure
backup_state_files() {
    local timestamp
    timestamp=$(date +%Y%m%d_%H%M%S)
    local backup_created=false

    # Backup workflow state if exists
    if [ -f "$STATE_FILE" ]; then
        local backup_state="$BACKUP_DIR/.workflow-state.$timestamp"
        if cp "$STATE_FILE" "$backup_state" 2>/dev/null; then
            echo -e "${GREEN}✓ Backed up workflow state to: $backup_state${NC}"
            backup_created=true
        else
            echo -e "${RED}Error: Failed to backup workflow state${NC}" >&2
            return 1
        fi
    fi

    # Backup template config if exists
    if [ -f "$CONFIG_FILE" ]; then
        local backup_config="$BACKUP_DIR/.template-config.$timestamp"
        if cp "$CONFIG_FILE" "$backup_config" 2>/dev/null; then
            echo -e "${GREEN}✓ Backed up template config to: $backup_config${NC}"
            backup_created=true
        else
            echo -e "${RED}Error: Failed to backup template config${NC}" >&2
            return 1
        fi
    fi

    if [ "$backup_created" = true ]; then
        # Keep only last 5 backups of each file type
        cleanup_old_backups
    fi

    return 0
}

# Clean up old backups (keep only last 5 of each type)
cleanup_old_backups() {
    # Clean workflow state backups
    local state_backups
    state_backups=$(ls -t "$BACKUP_DIR"/.workflow-state.* 2>/dev/null | tail -n +6 || true)
    if [ -n "$state_backups" ]; then
        echo "$state_backups" | xargs rm -f
    fi

    # Clean config backups
    local config_backups
    config_backups=$(ls -t "$BACKUP_DIR"/.template-config.* 2>/dev/null | tail -n +6 || true)
    if [ -n "$config_backups" ]; then
        echo "$config_backups" | xargs rm -f
    fi
}

# List available backups
list_backups() {
    echo -e "${BLUE}Available Backups:${NC}"
    echo ""

    # List workflow state backups
    local state_backups
    state_backups=$(ls -t "$BACKUP_DIR"/.workflow-state.* 2>/dev/null)
    if [ -n "$state_backups" ]; then
        echo "Workflow State:"
        echo "$state_backups" | while read -r backup; do
            local timestamp
            timestamp=$(basename "$backup" | sed 's/\.workflow-state\.//')
            echo "  • $timestamp"
        done
        echo ""
    fi

    # List config backups
    local config_backups
    config_backups=$(ls -t "$BACKUP_DIR"/.template-config.* 2>/dev/null)
    if [ -n "$config_backups" ]; then
        echo "Template Config:"
        echo "$config_backups" | while read -r backup; do
            local timestamp
            timestamp=$(basename "$backup" | sed 's/\.template-config\.//')
            echo "  • $timestamp"
        done
        echo ""
    fi

    if [ -z "$state_backups" ] && [ -z "$config_backups" ]; then
        echo "No backups found"
        echo ""
    fi
}

# Restore state file from backup
# $1: backup file path
restore_state_file() {
    local backup_file=$1
    local target_file

    if [[ "$backup_file" == *".workflow-state."* ]]; then
        target_file="$STATE_FILE"
    elif [[ "$backup_file" == *".template-config."* ]]; then
        target_file="$CONFIG_FILE"
    else
        echo -e "${RED}Error: Unknown backup file type${NC}"
        return 1
    fi

    if [ ! -f "$backup_file" ]; then
        echo -e "${RED}Error: Backup file not found: $backup_file${NC}"
        return 1
    fi

    # Create backup of current file before restoring
    if [ -f "$target_file" ]; then
        local timestamp
        timestamp=$(date +%Y%m%d_%H%M%S)
        cp "$target_file" "$BACKUP_DIR/$(basename "$target_file").before-restore.$timestamp"
    fi

    # Restore
    if cp "$backup_file" "$target_file"; then
        echo -e "${GREEN}✓ Restored from backup${NC}"
        return 0
    else
        echo -e "${RED}Error: Failed to restore from backup${NC}"
        return 1
    fi
}

# Interactive recovery prompt for workflow state
prompt_state_recovery() {
    local state_file="${1:-$STATE_FILE}"

    echo ""
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  Workflow State File Issue Detected${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
    echo "The workflow state file is invalid or corrupted."
    echo ""
    echo "Recovery options:"
    echo "  1. Reset to Phase 0 (start workflow from beginning)"
    echo "  2. Restore from backup (if available)"
    echo "  3. Manually fix the file"
    echo "  4. Exit"
    echo ""

    read -p "Choose an option (1-4): " -r choice
    echo ""

    case $choice in
        1)
            # Reset to phase 0
            echo "0" > "$state_file"
            if [ $? -eq 0 ]; then
                echo -e "${GREEN}✓ Workflow state reset to Phase 0${NC}"
                echo "Run ./workflow.sh to start from the beginning"
                return 0
            else
                echo -e "${RED}Error: Failed to reset workflow state${NC}"
                return 1
            fi
            ;;
        2)
            # Restore from backup
            list_backups

            local backups
            backups=$(ls -t "$BACKUP_DIR"/.workflow-state.* 2>/dev/null)
            if [ -z "$backups" ]; then
                echo -e "${RED}No backups available${NC}"
                return 1
            fi

            echo "Enter backup timestamp to restore (or press Enter to cancel):"
            read -p "Timestamp: " -r timestamp

            if [ -z "$timestamp" ]; then
                echo "Cancelled"
                return 1
            fi

            local backup_file="$BACKUP_DIR/.workflow-state.$timestamp"
            restore_state_file "$backup_file"
            return $?
            ;;
        3)
            # Manual fix
            echo "The workflow state file should contain a single number between 0 and 6."
            echo "File location: $state_file"
            echo ""
            echo "Current content:"
            cat "$state_file" 2>/dev/null || echo "(file not readable)"
            echo ""
            echo "Edit the file manually and run ./workflow.sh again"
            return 1
            ;;
        4)
            # Exit
            echo "Exiting. Please fix the issue and try again."
            return 1
            ;;
        *)
            echo -e "${RED}Invalid option${NC}"
            return 1
            ;;
    esac
}

# Interactive recovery prompt for template config
prompt_config_recovery() {
    local config_file="${1:-$CONFIG_FILE}"

    echo ""
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  Template Config File Issue Detected${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
    echo "The template configuration file is invalid or corrupted."
    echo ""
    echo "Recovery options:"
    echo "  1. Reconfigure (select tech stack again)"
    echo "  2. Restore from backup (if available)"
    echo "  3. Manually fix the file"
    echo "  4. Exit"
    echo ""

    read -p "Choose an option (1-4): " -r choice
    echo ""

    case $choice in
        1)
            # Reconfigure - remove config file and let workflow prompt
            rm -f "$config_file"
            echo -e "${GREEN}✓ Configuration cleared${NC}"
            echo "Run ./workflow.sh to select tech stack again"
            return 0
            ;;
        2)
            # Restore from backup
            list_backups

            local backups
            backups=$(ls -t "$BACKUP_DIR"/.template-config.* 2>/dev/null)
            if [ -z "$backups" ]; then
                echo -e "${RED}No backups available${NC}"
                return 1
            fi

            echo "Enter backup timestamp to restore (or press Enter to cancel):"
            read -p "Timestamp: " -r timestamp

            if [ -z "$timestamp" ]; then
                echo "Cancelled"
                return 1
            fi

            local backup_file="$BACKUP_DIR/.template-config.$timestamp"
            restore_state_file "$backup_file"
            return $?
            ;;
        3)
            # Manual fix
            echo "The template config file should contain:"
            echo "  TECH_STACK=<value>  (nodejs, python, react, go, documentation, research, or agnostic)"
            echo "  PROJECT_NAME=<name>"
            echo ""
            echo "File location: $config_file"
            echo ""
            echo "Current content:"
            cat "$config_file" 2>/dev/null || echo "(file not readable)"
            echo ""
            echo "Edit the file manually and run ./workflow.sh again"
            return 1
            ;;
        4)
            # Exit
            echo "Exiting. Please fix the issue and try again."
            return 1
            ;;
        *)
            echo -e "${RED}Invalid option${NC}"
            return 1
            ;;
    esac
}

# Validate all state files and prompt for recovery if needed
# Returns 0 if all valid or recovered, 1 if unrecoverable
validate_and_recover() {
    local has_errors=false

    # Validate workflow state
    if ! validate_workflow_state; then
        has_errors=true
        if ! prompt_state_recovery; then
            return 1
        fi
    fi

    # Validate template config
    if ! validate_template_config; then
        has_errors=true
        if ! prompt_config_recovery; then
            return 1
        fi
    fi

    if [ "$has_errors" = true ]; then
        echo ""
        echo -e "${GREEN}✓ State files validated and recovered${NC}"
        echo ""
    fi

    return 0
}
