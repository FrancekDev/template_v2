#!/bin/bash
# Ralph Loop - Autonomous Claude Code Agent Loop (Phase 6)
#
# This is Phase 6 of the Claude Build Workflow.
# For the complete workflow (Idea → PRD → Architecture → Build), run: ./workflow.sh
#
# This script can also be run standalone if you already have prd.json.
# Adapted for Claude Code in VSCode terminal
#
# Usage:
#   ./ralph-loop.sh                    # Complete all stories, max 10 iterations
#   ./ralph-loop.sh 20                 # Complete all stories, max 20 iterations
#   ./ralph-loop.sh 20 3               # Complete 3 stories, max 20 iterations
#   ./ralph-loop.sh 10 1               # Complete 1 story, max 10 iterations

set -e

# Configuration
MAX_ITERATIONS=${1:-10}
MAX_STORIES=${2:-999}  # Default: unlimited stories (999 is effectively unlimited)
PRD_FILE="prd.json"
PROGRESS_FILE="progress.txt"
PROMPT_FILE="CLAUDE.md"
BRANCH_FILE=".last-branch"
ARCHIVE_DIR="archive"

# Colors for output
BLUE='\033[0;34m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Functions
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

# Check if required files exist
check_prerequisites() {
    if [ ! -f "$PRD_FILE" ]; then
        log_error "Error: $PRD_FILE not found. Please create a PRD file first."
        exit 1
    fi

    if [ ! -f "$PROMPT_FILE" ]; then
        log_warning "Warning: $PROMPT_FILE not found. Using default prompt."
    fi

    if [ ! -f "$PROGRESS_FILE" ]; then
        log_info "Creating initial $PROGRESS_FILE"
        echo "# Progress Log" > "$PROGRESS_FILE"
        echo "Started: $(date)" >> "$PROGRESS_FILE"
        echo "" >> "$PROGRESS_FILE"
    fi
}

# Archive previous run if branch changed
archive_if_needed() {
    current_branch=$(git branch --show-current 2>/dev/null || echo "no-git")

    if [ -f "$BRANCH_FILE" ]; then
        last_branch=$(cat "$BRANCH_FILE")
        if [ "$current_branch" != "$last_branch" ]; then
            log_warning "Branch changed from $last_branch to $current_branch"
            timestamp=$(date +%Y%m%d_%H%M%S)
            archive_path="$ARCHIVE_DIR/${last_branch}_${timestamp}"

            mkdir -p "$archive_path"
            [ -f "$PRD_FILE" ] && cp "$PRD_FILE" "$archive_path/"
            [ -f "$PROGRESS_FILE" ] && cp "$PROGRESS_FILE" "$archive_path/"

            log_success "Archived previous run to $archive_path"

            # Reset progress for new branch
            echo "# Progress Log" > "$PROGRESS_FILE"
            echo "Branch: $current_branch" >> "$PROGRESS_FILE"
            echo "Started: $(date)" >> "$PROGRESS_FILE"
            echo "" >> "$PROGRESS_FILE"
        fi
    fi

    echo "$current_branch" > "$BRANCH_FILE"
}

# Count completed stories in prd.json
count_completed_stories() {
    jq '[.userStories[] | select(.passes == true)] | length' "$PRD_FILE"
}

# Main loop
main() {
    log_info "Starting Ralph Loop for Claude Code"
    log_info "Max iterations: $MAX_ITERATIONS"
    if [ "$MAX_STORIES" -lt 999 ]; then
        log_info "Max stories: $MAX_STORIES"
    else
        log_info "Max stories: unlimited"
    fi
    echo ""

    check_prerequisites
    archive_if_needed

    # Track initial completed count
    initial_completed=$(count_completed_stories)
    stories_completed_this_run=0

    for iteration in $(seq 1 "$MAX_ITERATIONS"); do
        echo ""
        echo "════════════════════════════════════════════════════════════"
        log_info "Iteration $iteration of $MAX_ITERATIONS"
        echo "════════════════════════════════════════════════════════════"
        echo ""

        # Create temporary file for output
        output_file=$(mktemp)

        # Kill any existing Claude processes to ensure completely fresh context
        log_info "Ensuring fresh context for iteration $iteration"
        pkill -f "claude" 2>/dev/null || true
        sleep 1

        # Create iteration-specific prompt that emphasizes fresh context
        iteration_prompt=$(mktemp)

        cat > "$iteration_prompt" <<EOF
# Iteration $iteration - FRESH CONTEXT

**IMPORTANT:** You are starting a NEW iteration with COMPLETELY FRESH CONTEXT.
You do NOT remember anything from previous iterations in this loop.

Your ONLY memory comes from:
- **Git commits** - Previous story implementations
- **progress.txt** - Learnings and patterns discovered
- **prd.json** - Task completion status

---

EOF

        # Append the main prompt
        if [ -f "$PROMPT_FILE" ]; then
            cat "$PROMPT_FILE" >> "$iteration_prompt"
        else
            cat >> "$iteration_prompt" <<'EOF'
Read prd.json and progress.txt. Pick the highest priority user story where passes: false.

Implement that single story. Run all quality checks (typecheck, lint, test).

If checks pass:
1. Update progress.txt with what you learned
2. Update AGENTS.md files in directories you changed
3. Commit with message: "feat: [story-id] brief description"
4. Mark story as passes: true in prd.json

If ALL stories have passes: true, respond with: <promise>COMPLETE</promise>
EOF
        fi

        log_info "Running Claude Code with fresh context"
        claude "$iteration_prompt" 2>&1 | tee "$output_file"

        # Cleanup iteration prompt
        rm -f "$iteration_prompt"

        # Check if completion signal was found
        if grep -q "<promise>COMPLETE</promise>" "$output_file"; then
            rm "$output_file"
            echo ""
            log_success "════════════════════════════════════════════════════════════"
            log_success "All tasks completed successfully!"
            log_success "════════════════════════════════════════════════════════════"
            exit 0
        fi

        rm "$output_file"

        # Check if we've completed enough stories
        current_completed=$(count_completed_stories)
        stories_completed_this_run=$((current_completed - initial_completed))

        if [ "$stories_completed_this_run" -ge "$MAX_STORIES" ]; then
            echo ""
            log_success "════════════════════════════════════════════════════════════"
            log_success "Completed $stories_completed_this_run stories (target: $MAX_STORIES)"
            log_success "Stopping as requested. Run ./ralph-loop.sh again to continue."
            log_success "════════════════════════════════════════════════════════════"
            exit 0
        fi

        # Pause before next iteration
        log_info "Iteration $iteration complete. Stories completed this run: $stories_completed_this_run/$MAX_STORIES"
        log_info "Continuing to next iteration..."
        sleep 2
    done

    echo ""
    log_error "════════════════════════════════════════════════════════════"
    log_error "Max iterations ($MAX_ITERATIONS) reached without completion"
    log_error "════════════════════════════════════════════════════════════"
    exit 1
}

# Run main function
main
