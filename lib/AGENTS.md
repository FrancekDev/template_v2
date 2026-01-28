# Agent Memory - lib/

## Purpose

This directory contains helper scripts that support the autonomous workflow. These scripts handle learning capture, backup/recovery, validation, and other utility functions.

## Script Categories

### Progress Management Scripts

**progress-backup.sh** (US-029)
- Centralized backup and recovery for progress.txt
- Automatic backup rotation (keeps last 5)
- Corruption detection and validation
- Interactive recovery mode
- Used by all scripts that modify progress.txt

Commands:
```bash
./lib/progress-backup.sh backup [file] [reason]    # Create backup
./lib/progress-backup.sh validate [file]           # Validate format
./lib/progress-backup.sh detect [file]             # Detect corruption
./lib/progress-backup.sh list [file]               # List backups
./lib/progress-backup.sh restore [file] [index]    # Restore backup
./lib/progress-backup.sh recover [file]            # Interactive recovery
```

**capture-learning.sh** (US-006a)
- Captures learnings to progress.txt after story completion
- Interactive CLI for entering story details
- Automatic formatting per CLAUDE.md structure
- Creates backup before modification
- Validates after modification

**review-learnings.sh** (US-006b)
- Review pending learnings for approval/rejection
- Adds `[APPROVED]` or `[REJECTED]` tags
- Creates backup before modifications
- Shows diff of what will be updated

**apply-learnings.sh** (US-006c)
- Applies approved learnings to SKILL.md or AGENTS.md
- Suggests target files based on content
- Creates backups before modifications
- Marks learnings as `[APPLIED]` after processing
- Logs all changes

**consolidate-progress.sh** (US-016)
- Consolidates progress.txt to reduce token usage
- Archives old or applied entries
- Keeps recent entries (last 30 days or last 20 entries)
- Creates backups before modifications
- Validates after consolidation

### Validation Scripts

**validate-prd.sh** (US-028)
- Validates prd.json structure and format
- Checks for required fields and valid JSON
- Detects circular dependencies in stories
- Provides clear error messages

**validate-state.sh** (US-020)
- Validates workflow state files
- Checks .workflow-state and .template-config
- Handles corrupted or invalid state gracefully
- Suggests recovery options

**check-progress-size.sh** (US-026)
- Monitors progress.txt size
- Warns when file exceeds thresholds
- Suggests consolidation when needed

**check-disk-space.sh** (US-026)
- Checks available disk space before operations
- Warns if space is low
- Prevents operations when critically low

### Configuration Scripts

**update-quality-checks.sh** (US-008)
- Configures quality checks based on tech stack
- Updates prd.json with appropriate checks
- Supports multiple tech stacks (Node.js, Python, React, etc.)

**check-dependencies.sh** (US-027)
- Checks for required dependencies
- Validates tool availability
- Provides installation instructions

### Skill Management Scripts

**fetch-skill.sh** (US-002, US-003, US-004)
- Fetches skills from external sources
- Handles network failures gracefully
- Creates skill directory structure

**list-skills.sh** (US-012)
- Lists all available skills
- Shows skill descriptions and categories
- Helps with skill discovery

**fetch-react-best-practices.sh** (US-005)
- Fetches React best practices documentation
- Handles Vercel guide unavailability
- Fallback to cached copy if needed

## Patterns and Conventions

### Backup Pattern (US-029)

All scripts that modify progress.txt follow this pattern:

```bash
# 1. Source the backup script
BACKUP_SCRIPT="$SCRIPT_DIR/progress-backup.sh"

# 2. Create backup before modification
"$BACKUP_SCRIPT" backup "$PROGRESS_FILE" "script-name"

# 3. Make modifications
# ... modify file ...

# 4. Validate after modification
"$BACKUP_SCRIPT" validate "$PROGRESS_FILE"
```

This ensures:
- Automatic backup creation with rotation
- Corruption detection before and after
- Easy recovery if something goes wrong
- Consistent validation across all scripts

### Error Handling Pattern

Scripts follow a consistent error handling pattern:

```bash
set -e  # Exit on error

# Check prerequisites
if [ ! -f "$REQUIRED_FILE" ]; then
    echo -e "${RED}✗ Error: $REQUIRED_FILE not found${NC}"
    exit 1
fi

# Perform operation with validation
if ! validate_operation; then
    echo -e "${RED}✗ Operation failed${NC}"
    exit 1
fi

echo -e "${GREEN}✓ Success${NC}"
```

### Logging Pattern

Scripts that make significant changes log their actions:

```bash
LOG_DIR="$PROJECT_ROOT/logs"
LOG_FILE="$LOG_DIR/script-name.log"

log_message() {
    local message="$1"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    mkdir -p "$LOG_DIR"
    echo "[$timestamp] $message" >> "$LOG_FILE"
}
```

Logs are stored in `logs/` directory and include:
- Timestamps for all operations
- Success/failure status
- File modifications
- Backup creation/restoration

## Dependencies

### Required Tools
- bash (3.2+)
- jq (for JSON manipulation)
- git (for version control)

### Optional Tools
- shellcheck (for script validation)
- iconv (for encoding validation)

## Common Gotchas

### Backup Rotation
- Only last 5 backups are kept per file
- Older backups are automatically deleted
- Manual backups can be created anytime
- Backups are stored in `.backups/` (excluded from git)

### Path Handling
All scripts use absolute paths:
```bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
```

This ensures scripts work regardless of where they're called from.

### Color Output
Scripts use ANSI color codes for better readability:
- Green (✓): Success
- Yellow (⚠): Warning
- Red (✗): Error
- Blue: Headers and info
- Cyan: Supplemental info

### Validation Logic

progress.txt validation checks for:
1. Valid UTF-8 encoding
2. Required sections present
3. Properly formatted story entries
4. File ends with newline
5. No malformed markdown headers

## Testing

Test scripts individually:
```bash
# Test backup functionality
./lib/progress-backup.sh backup
./lib/progress-backup.sh list
./lib/progress-backup.sh validate

# Test validation
./lib/validate-prd.sh
./lib/validate-state.sh

# Test learning workflow
./lib/capture-learning.sh    # Interactive
./lib/review-learnings.sh    # Interactive
./lib/apply-learnings.sh     # Interactive
```

Integration tests are in `tests/` directory and run via `./run-tests.sh`.

## Future Improvements

Potential enhancements (not currently planned):

1. **Automatic Recovery**: Auto-detect corruption and offer recovery
2. **Backup Compression**: Compress old backups to save space
3. **Remote Backups**: Sync backups to cloud storage
4. **Parallel Execution**: Run multiple operations in parallel
5. **Progress Dashboard**: Web UI for viewing progress and backups

## Related User Stories

- US-006a: Capture Learnings
- US-006b: Review Learnings
- US-006c: Apply Learnings
- US-008: Configure Quality Checks
- US-016: Consolidate Progress
- US-020: Handle Invalid State Files
- US-026: Handle Disk Space Limits
- US-027: Handle Missing Dependencies
- US-028: Handle Malformed PRD/JSON
- US-029: Handle Progress File Corruption (this story)
