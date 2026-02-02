#!/bin/bash
# Archive completed PRD and start fresh project
#
# This script implements the "One Active PRD Per Project" pattern.
# When a project completes, archive it and start fresh with a new PRD.
#
# Usage:
#   ./lib/archive-prd.sh                          # Archive with timestamp
#   ./lib/archive-prd.sh --project-name "Name"    # Archive with custom name
#   ./lib/archive-prd.sh --keep-template          # Archive but keep current prd.json
#   ./lib/archive-prd.sh --dry-run                # Show what would be done

set -euo pipefail

# Get script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# Files and directories
PRD_FILE="$PROJECT_ROOT/prd.json"
PROGRESS_FILE="$PROJECT_ROOT/progress.txt"
TASKS_DIR="$PROJECT_ROOT/tasks"
STATS_FILE="$PROJECT_ROOT/.ralph-stats.json"
ARCHIVE_DIR="$PROJECT_ROOT/archive"
ARCHIVE_LOG="$ARCHIVE_DIR/archive-log.txt"
TEMPLATE_FILE="$PROJECT_ROOT/templates/prd.template.json"

# Colors
BLUE='\033[0;34m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# Parse command-line arguments
PROJECT_NAME=""
KEEP_TEMPLATE=false
DRY_RUN=false

while [[ $# -gt 0 ]]; do
    case $1 in
        --project-name)
            PROJECT_NAME="$2"
            shift 2
            ;;
        --keep-template)
            KEEP_TEMPLATE=true
            shift
            ;;
        --dry-run)
            DRY_RUN=true
            shift
            ;;
        *)
            echo -e "${RED}✗ Unknown option: $1${NC}"
            echo ""
            echo "Usage: ./lib/archive-prd.sh [OPTIONS]"
            echo ""
            echo "Options:"
            echo "  --project-name NAME    Use custom project name instead of timestamp"
            echo "  --keep-template        Archive but keep current prd.json"
            echo "  --dry-run              Show what would be done without doing it"
            exit 1
            ;;
    esac
done

# Helper functions
log_info() {
    echo -e "${BLUE}ℹ ${NC}$1"
}

log_success() {
    echo -e "${GREEN}✓ ${NC}$1"
}

log_warning() {
    echo -e "${YELLOW}⚠ ${NC}$1"
}

log_error() {
    echo -e "${RED}✗ ${NC}$1"
}

# Check prerequisites
if [ ! -f "$PRD_FILE" ]; then
    log_error "Error: prd.json not found"
    exit 1
fi

# Determine archive directory name
if [ -n "$PROJECT_NAME" ]; then
    ARCHIVE_NAME="build-$PROJECT_NAME"
else
    TIMESTAMP=$(date +%Y-%m-%d)
    ARCHIVE_NAME="build-$TIMESTAMP"
fi

ARCHIVE_PATH="$ARCHIVE_DIR/$ARCHIVE_NAME"

# Show what we'll do
echo ""
log_info "Archive PRD Project"
echo "════════════════════════════════════════════════════════════"
echo ""
log_info "Archive directory: $ARCHIVE_NAME"

if [ "$DRY_RUN" = true ]; then
    log_warning "DRY RUN - No changes will be made"
fi

echo ""
log_info "Files to archive:"
[ -f "$PRD_FILE" ] && echo "  • prd.json"
[ -f "$PROGRESS_FILE" ] && echo "  • progress.txt"
[ -d "$TASKS_DIR" ] && echo "  • tasks/"
[ -f "$STATS_FILE" ] && echo "  • .ralph-stats.json"

if [ "$KEEP_TEMPLATE" = true ]; then
    echo ""
    log_info "Current prd.json will be kept (--keep-template)"
elif [ -f "$TEMPLATE_FILE" ]; then
    echo ""
    log_info "New prd.json will be created from template"
else
    echo ""
    log_warning "Template not found - you'll need to create prd.json manually"
fi

echo ""

# Confirm unless dry-run
if [ "$DRY_RUN" = false ]; then
    read -p "Proceed with archival? (y/n): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        log_warning "Archival cancelled"
        exit 0
    fi
    echo ""
fi

# Create archive directory
if [ "$DRY_RUN" = false ]; then
    mkdir -p "$ARCHIVE_PATH"
    log_success "Created archive directory: $ARCHIVE_PATH"
else
    log_info "Would create: $ARCHIVE_PATH"
fi

# Archive prd.json
if [ -f "$PRD_FILE" ]; then
    if [ "$DRY_RUN" = false ]; then
        cp "$PRD_FILE" "$ARCHIVE_PATH/prd.json"
        log_success "Archived prd.json"
    else
        log_info "Would archive: prd.json"
    fi
fi

# Archive progress.txt
if [ -f "$PROGRESS_FILE" ]; then
    if [ "$DRY_RUN" = false ]; then
        cp "$PROGRESS_FILE" "$ARCHIVE_PATH/progress.txt"
        log_success "Archived progress.txt"
    else
        log_info "Would archive: progress.txt"
    fi
fi

# Archive tasks/ directory
if [ -d "$TASKS_DIR" ]; then
    if [ "$DRY_RUN" = false ]; then
        cp -r "$TASKS_DIR" "$ARCHIVE_PATH/tasks"
        log_success "Archived tasks/ directory"
    else
        log_info "Would archive: tasks/"
    fi
fi

# Archive .ralph-stats.json
if [ -f "$STATS_FILE" ]; then
    if [ "$DRY_RUN" = false ]; then
        cp "$STATS_FILE" "$ARCHIVE_PATH/.ralph-stats.json"
        log_success "Archived .ralph-stats.json"
    else
        log_info "Would archive: .ralph-stats.json"
    fi
fi

# Log the archive
if [ "$DRY_RUN" = false ]; then
    mkdir -p "$ARCHIVE_DIR"
    echo "$(date '+%Y-%m-%d %H:%M:%S') - Archived to $ARCHIVE_NAME" >> "$ARCHIVE_LOG"
    log_success "Updated archive log"
else
    log_info "Would update: archive-log.txt"
fi

# Create fresh prd.json from template (unless --keep-template)
if [ "$KEEP_TEMPLATE" = false ]; then
    if [ -f "$TEMPLATE_FILE" ]; then
        if [ "$DRY_RUN" = false ]; then
            cp "$TEMPLATE_FILE" "$PRD_FILE"
            log_success "Created fresh prd.json from template"
        else
            log_info "Would create: fresh prd.json from template"
        fi
    else
        log_warning "Template not found at $TEMPLATE_FILE"
        log_warning "You'll need to create prd.json manually"
    fi
fi

# Summary
echo ""
echo "════════════════════════════════════════════════════════════"
if [ "$DRY_RUN" = true ]; then
    log_info "Dry run complete - no changes made"
else
    log_success "Archive complete!"
fi
echo ""
log_info "Archived to: $ARCHIVE_PATH"

if [ "$KEEP_TEMPLATE" = false ] && [ -f "$TEMPLATE_FILE" ]; then
    echo ""
    log_info "Next steps:"
    echo "  1. Edit prd.json with your new project details"
    echo "  2. Run ./workflow.sh to generate a new PRD"
    echo "  3. Run ./ralph-loop.sh to build autonomously"
fi

echo ""
