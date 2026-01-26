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

# Get current story being worked on (highest priority with passes: false and all dependencies met)
get_current_story_id() {
    jq -r '
    # Store root object in variable
    . as $root |
    # Create a lookup map of story id -> passes status
    ($root.userStories | map({(.id): .passes}) | add) as $status_map |

    # Filter stories to those that are incomplete and have all dependencies met
    [$root.userStories[] |
        select(.passes == false) |
        select(
            # If no dependencies, always eligible
            (.dependencies | length == 0) or
            # If has dependencies, all must have passes: true
            (.dependencies | all($status_map[.] == true))
        )
    ] |

    # Sort by numeric priority: high=0, medium=1, low=2
    sort_by(
        if .priority == "high" then 0
        elif .priority == "medium" then 1
        else 2
        end
    ) |

    # Return first story ID or "NONE"
    .[0].id // "NONE"
    ' "$PRD_FILE"
}

# Get prd.json modification timestamp
get_prd_mtime() {
    if [[ "$OSTYPE" == "darwin"* ]]; then
        stat -f %m "$PRD_FILE"
    else
        stat -c %Y "$PRD_FILE"
    fi
}

# Prompt user for action after failures
prompt_user_action() {
    local story_id=$1
    local consecutive_failures=$2

    echo ""
    log_warning "Story $story_id has failed $consecutive_failures consecutive times."
    echo ""
    echo "What would you like to do?"
    echo "  (r) Retry - Try the story again"
    echo "  (s) Skip - Mark as incomplete and move to next story"
    echo "  (a) Abort - Stop the loop"
    echo ""
    read -r -p "Choice [r/s/a]: " choice

    case "$choice" in
        r|R)
            echo "retry"
            ;;
        s|S)
            echo "skip"
            ;;
        a|A)
            echo "abort"
            ;;
        *)
            log_warning "Invalid choice, defaulting to retry"
            echo "retry"
            ;;
    esac
}

# Main loop
main() {
    log_info "Starting Ralph Loop for Claude Code"
    log_info "Max iterations per story: $MAX_ITERATIONS"
    if [ "$MAX_STORIES" -lt 999 ]; then
        log_info "Max stories to complete: $MAX_STORIES"
    else
        log_info "Max stories to complete: unlimited"
    fi
    echo ""

    check_prerequisites
    archive_if_needed

    # Track initial completed count and stories
    initial_completed=$(count_completed_stories)
    stories_completed_this_run=0

    # Per-story tracking
    current_story_id=""
    last_story_id=""
    story_iteration=0
    consecutive_failures=0

    # Global iteration counter (for total loop safety)
    global_iteration=0
    max_global_iterations=$((MAX_ITERATIONS * MAX_STORIES * 2))  # Safety net

    while true; do
        global_iteration=$((global_iteration + 1))

        # Safety check: prevent infinite loops
        if [ $global_iteration -gt $max_global_iterations ]; then
            log_error "Global iteration limit reached ($max_global_iterations). Aborting."
            exit 1
        fi

        # Get current story
        current_story_id=$(get_current_story_id)

        # Check if all stories are complete
        if [ "$current_story_id" = "NONE" ]; then
            echo ""
            log_success "════════════════════════════════════════════════════════════"
            log_success "All tasks completed successfully!"
            log_success "════════════════════════════════════════════════════════════"
            exit 0
        fi

        # Check if we've moved to a new story (iteration counter resets)
        if [ "$current_story_id" != "$last_story_id" ]; then
            if [ -n "$last_story_id" ]; then
                log_success "Story $last_story_id completed! Moving to next story."
                echo ""
            fi
            story_iteration=0
            consecutive_failures=0
            last_story_id="$current_story_id"
        fi

        # Increment per-story iteration counter
        story_iteration=$((story_iteration + 1))

        # Check if we've exceeded max iterations for this story
        if [ $story_iteration -gt $MAX_ITERATIONS ]; then
            log_error "Story $current_story_id exceeded max iterations ($MAX_ITERATIONS)"
            log_error "Consider breaking this story into smaller pieces or increasing MAX_ITERATIONS"
            exit 1
        fi

        echo ""
        echo "════════════════════════════════════════════════════════════"
        log_info "Story: $current_story_id | Iteration $story_iteration/$MAX_ITERATIONS"
        echo "════════════════════════════════════════════════════════════"
        echo ""

        # Get prd.json timestamp before execution
        prd_mtime_before=$(get_prd_mtime)

        # Create temporary file for output
        output_file=$(mktemp)

        # Kill any existing Claude processes to ensure completely fresh context
        log_info "Ensuring fresh context for story $current_story_id (iteration $story_iteration)"
        pkill -f "claude" 2>/dev/null || true
        sleep 1

        # Create iteration-specific prompt that emphasizes fresh context
        iteration_prompt=$(mktemp)

        cat > "$iteration_prompt" <<EOF
# Iteration $story_iteration for Story $current_story_id - FRESH CONTEXT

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

        # Run claude and capture exit code
        # Skip all permission checks for autonomous operation
        # Safe for local development - all changes tracked by git
        set +e  # Don't exit on error, we want to handle it
        claude --dangerously-skip-permissions "$iteration_prompt" 2>&1 | tee "$output_file"
        claude_exit_code=$?
        set -e

        # Cleanup iteration prompt
        rm -f "$iteration_prompt"

        # Get prd.json timestamp after execution
        prd_mtime_after=$(get_prd_mtime)

        # Determine iteration status
        iteration_status="unknown"

        # Check if completion signal was found
        if grep -q "<promise>COMPLETE</promise>" "$output_file"; then
            rm "$output_file"
            echo ""
            log_success "════════════════════════════════════════════════════════════"
            log_success "All tasks completed successfully!"
            log_success "════════════════════════════════════════════════════════════"
            exit 0
        fi

        # Check if prd.json was modified (progress made)
        if [ "$prd_mtime_after" -gt "$prd_mtime_before" ]; then
            iteration_status="success"
            consecutive_failures=0
            log_success "Progress detected: prd.json was modified"
        elif [ $claude_exit_code -ne 0 ]; then
            iteration_status="failed"
            consecutive_failures=$((consecutive_failures + 1))
            log_error "Claude command failed with exit code: $claude_exit_code"
        else
            iteration_status="no_progress"
            consecutive_failures=$((consecutive_failures + 1))
            log_warning "No progress detected: prd.json was not modified"
        fi

        rm "$output_file"

        # Log iteration result
        log_info "Iteration $story_iteration/$MAX_ITERATIONS - Story $current_story_id - Status: [$iteration_status]"

        # Check for consecutive failures
        if [ $consecutive_failures -ge 2 ]; then
            user_action=$(prompt_user_action "$current_story_id" "$consecutive_failures")

            case "$user_action" in
                retry)
                    log_info "Retrying story $current_story_id..."
                    consecutive_failures=0  # Reset failure counter for fresh attempt
                    ;;
                skip)
                    log_warning "Skipping story $current_story_id"
                    # Mark story as having issues in a comment (preserve passes: false)
                    # Just move to next story by continuing loop
                    last_story_id=""  # Force story change detection
                    consecutive_failures=0
                    continue
                    ;;
                abort)
                    log_error "Build loop aborted by user"
                    exit 1
                    ;;
            esac
        fi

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
        log_info "Stories completed this run: $stories_completed_this_run/$MAX_STORIES"
        log_info "Continuing to next iteration..."
        sleep 2
    done
}

# Run main function
main
