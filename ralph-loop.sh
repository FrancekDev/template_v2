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
#   ./ralph-loop.sh                    # Complete all stories, max 10 iterations, 3 API retries, 3 QC failures
#   ./ralph-loop.sh 20                 # Complete all stories, max 20 iterations, 3 API retries, 3 QC failures
#   ./ralph-loop.sh 20 3               # Complete 3 stories, max 20 iterations, 3 API retries, 3 QC failures
#   ./ralph-loop.sh 10 1 5             # Complete 1 story, max 10 iterations, 5 API retries, 3 QC failures
#   ./ralph-loop.sh 10 1 5 5           # Complete 1 story, max 10 iterations, 5 API retries, 5 QC failures

set -e

# Get script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Source dependency checking library
if [ -f "$SCRIPT_DIR/lib/check.sh" ]; then
    source "$SCRIPT_DIR/lib/check.sh"
fi

# Source stage display library
if [ -f "$SCRIPT_DIR/lib/stage-display.sh" ]; then
    source "$SCRIPT_DIR/lib/stage-display.sh"
fi

# Configuration
MAX_ITERATIONS=${1:-10}
MAX_STORIES=${2:-999}  # Default: unlimited stories (999 is effectively unlimited)
MAX_API_RETRIES=${3:-3}  # Maximum retry attempts for API failures (default: 3)
MAX_QUALITY_CHECK_FAILURES=${4:-3}  # Maximum consecutive quality check failures before prompting (default: 3)
PRD_FILE="prd.json"
PROGRESS_FILE="progress.txt"
PROMPT_FILE="CLAUDE.md"
BRANCH_FILE=".last-branch"
ARCHIVE_DIR="archive"

# Session tracking
SESSION_START_TIME=""
STORY_START_TIME=""
STATS_FILE=".ralph-stats.json"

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

# Timing helpers
get_timestamp() {
    date +%s
}

format_duration() {
    local seconds=$1
    local hours=$((seconds / 3600))
    local minutes=$(((seconds % 3600) / 60))
    local secs=$((seconds % 60))

    if [ $hours -gt 0 ]; then
        echo "${hours}h ${minutes}m ${secs}s"
    elif [ $minutes -gt 0 ]; then
        echo "${minutes}m ${secs}s"
    else
        echo "${secs}s"
    fi
}

calculate_average_time() {
    local total=$1
    local count=$2

    if [ $count -eq 0 ]; then
        echo 0
    else
        echo $((total / count))
    fi
}

# Check if required files exist
check_prerequisites() {
    # Check for core dependencies
    if [ "$(type -t check_git)" = "function" ] && ! should_skip_checks; then
        log_info "Checking dependencies..."
        echo ""

        # Check core tools
        check_git
        check_jq true
        check_claude

        # Check quality check dependencies from prd.json
        if [ -f "$PRD_FILE" ]; then
            local quality_checks=$(jq -r '.qualityChecks[]' "$PRD_FILE" 2>/dev/null || echo "")
            if [ -n "$quality_checks" ]; then
                echo ""
                echo "Checking quality check dependencies..."
                while IFS= read -r check; do
                    check_quality_check_deps "$check"
                done <<< "$quality_checks"
            fi
        fi

        # Print summary
        if [ ${#MISSING_DEPS[@]} -gt 0 ]; then
            echo ""
            log_error "Missing ${#MISSING_DEPS[@]} required dependencies. See above for details."
            echo ""
            echo "Options:"
            echo "  1. Install the missing dependencies"
            echo "  2. Skip dependency checks: SKIP_DEPENDENCY_CHECK=1 ./ralph-loop.sh"
            echo ""
            exit 1
        fi

        echo ""
        log_success "All dependencies are available"
        echo ""
    fi

    if [ ! -f "$PRD_FILE" ]; then
        log_error "Error: $PRD_FILE not found. Please create a PRD file first."
        exit 1
    fi

    # Validate PRD file structure and content
    if [ -f "$SCRIPT_DIR/lib/validate-prd.sh" ]; then
        echo ""
        if ! "$SCRIPT_DIR/lib/validate-prd.sh" "$PRD_FILE"; then
            log_error "PRD validation failed. Fix errors above before running build."
            exit 1
        fi
        echo ""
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

# Get story title from prd.json
get_story_title() {
    local story_id=$1
    jq -r ".userStories[] | select(.id == \"$story_id\") | .title" "$PRD_FILE"
}

# Get short description (first 100 chars)
get_story_description_short() {
    local story_id=$1
    jq -r ".userStories[] | select(.id == \"$story_id\") | .description[:100]" "$PRD_FILE"
}

# Show progress bar
show_progress_bar() {
    local current=$1
    local total=$2
    local width=50

    # Calculate percentage
    local percentage=0
    if [ $total -gt 0 ]; then
        percentage=$((current * 100 / total))
    fi

    # Calculate filled blocks
    local filled=$((width * current / total))
    if [ $filled -gt $width ]; then
        filled=$width
    fi

    # Build progress bar
    local bar="["
    for ((i=0; i<filled; i++)); do
        bar="${bar}█"
    done
    for ((i=filled; i<width; i++)); do
        bar="${bar}░"
    done
    bar="${bar}]"

    echo -e "${BLUE}Overall Progress: ${bar} ${percentage}% (${current}/${total})${NC}"
}

# Show time estimate
show_time_estimate() {
    local completed=$1
    local total=$2
    local elapsed=$3

    if [ $completed -eq 0 ]; then
        echo -e "${BLUE}Time remaining: calculating...${NC}"
        return
    fi

    local avg_time=$((elapsed / completed))
    local remaining=$((total - completed))
    local estimated_remaining=$((avg_time * remaining))

    echo -e "${BLUE}Time remaining (estimate): $(format_duration $estimated_remaining)${NC}"
}

# Show end-of-run summary report
show_summary_report() {
    if [ ! -f "$STATS_FILE" ]; then
        return
    fi

    local session_end=$(get_timestamp)
    local session_start=$(jq -r '.session_start' "$STATS_FILE" 2>/dev/null || echo "$session_end")
    local total_time=$((session_end - session_start))

    local completed_count=$(jq '.completed_stories | length' "$STATS_FILE" 2>/dev/null || echo 0)
    local failed_count=$(jq '.failed_stories | length' "$STATS_FILE" 2>/dev/null || echo 0)

    # Calculate averages
    local total_duration=0
    local total_iterations=0
    if [ $completed_count -gt 0 ]; then
        total_duration=$(jq '[.completed_stories[].duration] | add' "$STATS_FILE" 2>/dev/null || echo 0)
        total_iterations=$(jq '[.completed_stories[].iterations] | add' "$STATS_FILE" 2>/dev/null || echo 0)
    fi

    local avg_time=$(calculate_average_time $total_duration $completed_count)
    local avg_iterations=0
    if [ $completed_count -gt 0 ]; then
        avg_iterations=$((total_iterations / completed_count))
    fi

    echo ""
    echo "════════════════════════════════════════════════════════════"
    log_success "BUILD SESSION COMPLETE"
    echo "════════════════════════════════════════════════════════════"
    echo ""
    log_info "SESSION STATISTICS"
    echo "Total session time: $(format_duration $total_time)"
    echo "Stories completed: $completed_count"
    echo "Stories failed/skipped: $failed_count"
    if [ $completed_count -gt 0 ]; then
        echo "Average time per story: $(format_duration $avg_time)"
        echo "Average iterations per story: $avg_iterations"
    fi

    # Show completed stories
    if [ $completed_count -gt 0 ]; then
        echo ""
        echo "════════════════════════════════════════════════════════════"
        log_success "COMPLETED STORIES ($completed_count)"
        echo "════════════════════════════════════════════════════════════"
        echo ""

        jq -r '.completed_stories[] | "  \(.id): \(.title)\n    Duration: \(.duration)s | Iterations: \(.iterations)"' "$STATS_FILE" | while IFS= read -r line; do
            if [[ "$line" =~ ^[[:space:]]*US- ]]; then
                echo -e "${GREEN}✓${NC} $line"
            else
                # Format duration
                if [[ "$line" =~ Duration:\ ([0-9]+)s ]]; then
                    local dur="${BASH_REMATCH[1]}"
                    local formatted=$(format_duration $dur)
                    line=$(echo "$line" | sed "s/Duration: ${dur}s/Duration: $formatted/")
                fi
                echo "    $line"
            fi
        done
    fi

    # Show failed/skipped stories
    if [ $failed_count -gt 0 ]; then
        echo ""
        echo "════════════════════════════════════════════════════════════"
        log_warning "FAILED/SKIPPED STORIES ($failed_count)"
        echo "════════════════════════════════════════════════════════════"
        echo ""

        jq -r '.failed_stories[] | "  \(.id): \(.title)\n    Reason: \(.reason)"' "$STATS_FILE" | while IFS= read -r line; do
            if [[ "$line" =~ ^[[:space:]]*US- ]]; then
                echo -e "${RED}✗${NC} $line"
            else
                echo "    $line"
            fi
        done
    fi

    # Overall progress
    echo ""
    echo "════════════════════════════════════════════════════════════"
    local current_completed=$(count_completed_stories)
    local total_stories=$(jq '.userStories | length' "$PRD_FILE")
    show_progress_bar $current_completed $total_stories
    echo "════════════════════════════════════════════════════════════"
    echo ""
}

# Verify that all stories are actually complete
verify_all_stories_complete() {
    local incomplete_count
    incomplete_count=$(jq '[.userStories[] | select(.passes == false)] | length' "$PRD_FILE")
    [ "$incomplete_count" -eq 0 ]
}

# Get prd.json passes snapshot as JSON
# Returns a sorted array of story IDs and their passes status
get_prd_passes_snapshot() {
    if [ ! -f "$PRD_FILE" ]; then
        echo "[]"
        return 0
    fi

    # Extract passes array with story IDs, sorted for consistency
    # Returns format: [{"id":"US-001","passes":true}, ...]
    jq -c '[.userStories[] | {id: .id, passes: .passes}] | sort_by(.id)' "$PRD_FILE" 2>/dev/null || echo "[]"
}

# Detect if progress was made (any story changed from passes:false to passes:true)
# $1: snapshot before
# $2: snapshot after
detect_prd_progress() {
    local before="$1"
    local after="$2"

    # Handle malformed JSON
    if ! echo "$before" | jq empty 2>/dev/null; then
        echo "error: malformed JSON in before snapshot" >&2
        return 1
    fi

    if ! echo "$after" | jq empty 2>/dev/null; then
        echo "error: malformed JSON in after snapshot" >&2
        return 1
    fi

    # Check if any story changed from passes:false to passes:true
    # Count as progress if: existing story changed false->true OR new story added with true
    local progress_made
    progress_made=$(jq -n \
        --argjson before "$before" \
        --argjson after "$after" \
        '
        ($before | map({(.id): .passes}) | add // {}) as $b |
        ($after | map({(.id): .passes}) | add // {}) as $a |
        # Find stories that changed from false to true
        # Use ($b[.key] // false) to default to false for new stories
        $a | to_entries | map(select(.value == true and ($b[.key] // false) == false)) | length > 0
        ')

    if [ "$progress_made" = "true" ]; then
        return 0  # Progress detected
    else
        return 1  # No progress
    fi
}

# Detect quality check failures in Claude output
detect_quality_check_failure() {
    local output_file=$1

    # Check for common quality check failure patterns
    if grep -qi "typecheck.*fail\|lint.*fail\|test.*fail\|quality.*check.*fail" "$output_file"; then
        echo "true"
        return 0
    fi

    # Check for specific tool failures
    if grep -qi "tsc.*error\|eslint.*error\|pytest.*failed\|jest.*failed" "$output_file"; then
        echo "true"
        return 0
    fi

    # Check for quality check command failures in bash output
    if grep -qi "npm run.*failed\|command.*failed.*exit code" "$output_file"; then
        echo "true"
        return 0
    fi

    echo "false"
    return 0
}

# Parse and display individual quality check statuses from Claude output
parse_and_display_quality_checks() {
    local output_file=$1

    # Get quality checks from prd.json
    if [ ! -f "$PRD_FILE" ]; then
        return
    fi

    local checks
    checks=$(jq -r '.qualityChecks[]?' "$PRD_FILE" 2>/dev/null)

    if [ -z "$checks" ]; then
        update_last_substage "No quality checks defined" "skipped" ""
        return
    fi

    local check_count=0
    local total_checks
    total_checks=$(echo "$checks" | wc -l | tr -d ' ')

    # Process each quality check
    while IFS= read -r check; do
        check_count=$((check_count + 1))

        # Extract check name (remove common prefixes)
        local check_name
        check_name=$(echo "$check" | sed 's/^npm run //' | sed 's/^bash -c //' | sed "s/'//g" | cut -d' ' -f1)

        # Detect if this is the last check
        local is_last=false
        if [ $check_count -eq "$total_checks" ]; then
            is_last=true
        fi

        # Look for check execution in output
        if grep -q "$check" "$output_file"; then
            # Check ran - determine result
            if grep -A10 "$check" "$output_file" | grep -qi "error\|fail\|✗"; then
                if [ "$is_last" = true ]; then
                    update_last_substage "$check_name" "failed" "$(get_elapsed_display)"
                else
                    update_substage "$check_name" "failed" "$(get_elapsed_display)"
                fi
            else
                # Assume passed if no error indicators found
                if [ "$is_last" = true ]; then
                    update_last_substage "$check_name" "passed" "$(get_elapsed_display)"
                else
                    update_substage "$check_name" "passed" "$(get_elapsed_display)"
                fi
            fi
        else
            # Check not found in output - likely skipped or not reached
            if [ "$is_last" = true ]; then
                update_last_substage "$check_name" "skipped" ""
            else
                update_substage "$check_name" "skipped" ""
            fi
        fi
    done <<< "$checks"
}

# Extract and display quality check errors
show_quality_check_errors() {
    local output_file=$1

    echo ""
    log_error "════════════════════════════════════════════════════════════"
    log_error "Quality Check Failure Details"
    log_error "════════════════════════════════════════════════════════════"
    echo ""

    # Show relevant error lines (last 50 lines or error context)
    if grep -qi "error\|fail\|✗" "$output_file"; then
        grep -i "error\|fail\|✗" "$output_file" | tail -50
    else
        tail -30 "$output_file"
    fi

    echo ""
    log_info "To debug quality checks individually, try:"

    # Extract quality checks from prd.json
    if [ -f "$PRD_FILE" ]; then
        jq -r '.qualityChecks[]' "$PRD_FILE" 2>/dev/null | while read -r check; do
            echo "  $check"
        done
    fi

    echo ""
    log_info "See docs/QUALITY-CHECKS.md for troubleshooting common issues"
    echo ""
}

# Prompt user for action after failures
prompt_user_action() {
    local story_id=$1
    local consecutive_failures=$2
    local is_quality_check_failure=$3

    echo ""
    if [ "$is_quality_check_failure" = "true" ]; then
        log_warning "Story $story_id: Quality checks have failed $consecutive_failures consecutive times."
    else
        log_warning "Story $story_id has failed $consecutive_failures consecutive times."
    fi
    echo ""
    echo "What would you like to do?"
    echo "  (r) Retry - Try the story again"
    echo "  (s) Skip story - Mark as incomplete and move to next story"
    if [ "$is_quality_check_failure" = "true" ]; then
        echo "  (c) Skip checks - Continue without quality checks (not recommended)"
    fi
    echo "  (a) Abort - Stop the loop"
    echo ""

    # Switch to wait mode during user prompt
    switch_to_wait_mode

    read -r -p "Choice [r/s/c/a]: " choice

    # Switch back to work mode after user responds
    switch_to_work_mode

    case "$choice" in
        r|R)
            echo "retry"
            ;;
        s|S)
            echo "skip"
            ;;
        c|C)
            if [ "$is_quality_check_failure" = "true" ]; then
                echo "skip_checks"
            else
                log_warning "Invalid choice (skip checks only available for quality check failures), defaulting to retry"
                echo "retry"
            fi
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

# Detect API error type from Claude output
detect_api_error() {
    local output_file=$1

    # Check for rate limiting (429)
    if grep -qi "rate.*limit\|429\|too many requests" "$output_file"; then
        echo "rate_limit"
        return 0
    fi

    # Check for server errors (500, 503, timeout)
    if grep -qi "500\|503\|internal.*error\|service.*unavailable\|timeout\|timed out" "$output_file"; then
        echo "server_error"
        return 0
    fi

    # Check for network/connection errors
    if grep -qi "connection.*refused\|connection.*reset\|network.*error\|could not connect" "$output_file"; then
        echo "network_error"
        return 0
    fi

    # Check for API authentication issues
    if grep -qi "unauthorized\|authentication.*failed\|invalid.*api.*key\|401\|403" "$output_file"; then
        echo "auth_error"
        return 0
    fi

    echo "none"
    return 0
}

# Calculate exponential backoff delay
calculate_backoff() {
    local attempt=$1
    local base_delay=5  # Base delay in seconds

    # Exponential backoff: 5s, 10s, 20s, 40s, etc.
    local delay=$((base_delay * (2 ** (attempt - 1))))

    # Cap at 60 seconds
    if [ $delay -gt 60 ]; then
        delay=60
    fi

    echo $delay
}

# Retry Claude command with exponential backoff
retry_claude_command() {
    local iteration_prompt=$1
    local output_file=$2
    local max_retries=$MAX_API_RETRIES
    local attempt=1
    local claude_exit_code=0

    while [ $attempt -le $((max_retries + 1)) ]; do
        # First attempt is not a retry
        if [ $attempt -gt 1 ]; then
            local delay=$(calculate_backoff $((attempt - 1)))
            log_info "Retry attempt $((attempt - 1))/$max_retries in ${delay}s..."

            # Switch to wait mode during retry delay
            switch_to_wait_mode
            update_substage "API retry backoff" "running" "waiting ${delay}s"
            sleep $delay
            switch_to_work_mode
        fi

        # Kill any existing Claude processes for fresh context
        pkill -f "claude" 2>/dev/null || true
        sleep 1

        # Update substage with attempt info
        if [ $attempt -gt 1 ]; then
            update_substage "Running Claude Code" "running" "attempt $attempt/$((max_retries + 1))"
        else
            log_info "Running Claude Code (attempt $attempt/$((max_retries + 1)))..."
        fi

        # Run claude and capture exit code
        set +e
        claude --dangerously-skip-permissions "$iteration_prompt" 2>&1 | tee "$output_file"
        claude_exit_code=$?
        set -e

        # Check for API-specific errors
        local error_type=$(detect_api_error "$output_file")

        # Success case
        if [ $claude_exit_code -eq 0 ] && [ "$error_type" = "none" ]; then
            echo $claude_exit_code
            return 0
        fi

        # Handle specific error types
        case "$error_type" in
            rate_limit)
                log_warning "API rate limit detected (429)"
                if [ $attempt -le $max_retries ]; then
                    local delay=$(calculate_backoff $attempt)
                    log_warning "Rate limited. Waiting ${delay}s before retry..."
                else
                    log_error "Rate limit exceeded after $max_retries retries"
                    echo $claude_exit_code
                    return 1
                fi
                ;;
            server_error)
                log_warning "API server error detected (5xx or timeout)"
                if [ $attempt -le $max_retries ]; then
                    log_warning "Server error. Retrying with exponential backoff..."
                else
                    log_error "Server errors persisted after $max_retries retries"
                    echo $claude_exit_code
                    return 1
                fi
                ;;
            network_error)
                log_warning "Network connection error detected"
                if [ $attempt -le $max_retries ]; then
                    log_warning "Network issue. Retrying..."
                else
                    log_error "Network errors persisted after $max_retries retries"
                    echo $claude_exit_code
                    return 1
                fi
                ;;
            auth_error)
                log_error "Authentication error detected (401/403)"
                log_error "Please check your Claude API key configuration"
                echo $claude_exit_code
                return 1  # Don't retry auth errors
                ;;
            none)
                # Non-API error, return immediately
                if [ $claude_exit_code -ne 0 ]; then
                    log_warning "Claude failed with exit code $claude_exit_code (non-API error)"
                fi
                echo $claude_exit_code
                return 0
                ;;
        esac

        attempt=$((attempt + 1))
    done

    # Should never reach here, but return last exit code
    echo $claude_exit_code
    return 1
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
    log_info "API retry attempts: $MAX_API_RETRIES"
    log_info "Quality check failure threshold: $MAX_QUALITY_CHECK_FAILURES"
    echo ""

    check_prerequisites
    archive_if_needed

    # Initialize session tracking
    SESSION_START_TIME=$(get_timestamp)
    cat > "$STATS_FILE" <<EOF
{
  "session_start": $SESSION_START_TIME,
  "completed_stories": [],
  "failed_stories": [],
  "iterations_per_story": {},
  "time_per_story": {}
}
EOF

    # Initialize stage display
    init_stage_display

    # Stage 1: Prerequisites & Initialization
    start_stage 1 "Prerequisites & Initialization"

    # Check available disk space before starting build
    update_substage "Disk space check" "running" ""
    if [ -f "./lib/check.sh" ]; then
        ./lib/check.sh disk || exit 1  # Exit on critical disk space
    fi
    update_substage "Disk space check" "passed" "0m 0s"

    # Check progress.txt size and warn if consolidation needed
    update_substage "Progress file check" "running" ""
    if [ -f "./lib/check.sh" ]; then
        ./lib/check.sh progress || true  # Continue even if warning
    fi
    update_last_substage "Progress file check" "passed" "0m 0s"

    complete_stage

    # Track initial completed count and stories
    initial_completed=$(count_completed_stories)
    stories_completed_this_run=0

    # Per-story tracking
    current_story_id=""
    last_story_id=""
    story_iteration=0
    consecutive_failures=0
    consecutive_quality_check_failures=0
    skip_quality_checks=false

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
            show_summary_report

            # Offer to consolidate progress.txt
            echo ""
            log_success "All stories complete! 🎉"
            echo ""

            # Check if consolidation would be beneficial
            if [ -f "$PROGRESS_FILE" ]; then
                file_size=$(du -k "$PROGRESS_FILE" | cut -f1)
                # Offer consolidation if file > 100KB
                if [ $file_size -gt 100 ]; then
                    echo -e "${YELLOW}Your progress.txt is ${file_size}KB.${NC}"
                    echo "Would you like to consolidate it to reduce token usage?"
                    echo ""
                    echo -n "Run consolidation? (y/n): "
                    read -r consolidate_choice

                    if [ "$consolidate_choice" = "y" ] || [ "$consolidate_choice" = "Y" ]; then
                        if [ -f "./lib/learning.sh" ]; then
                            echo ""
                            ./lib/learning.sh consolidate
                        else
                            log_warning "Consolidation script not found at ./lib/learning.sh"
                        fi
                    fi
                fi
            fi

            exit 0
        fi

        # Check if we've moved to a new story (iteration counter resets)
        if [ "$current_story_id" != "$last_story_id" ]; then
            if [ -n "$last_story_id" ]; then
                log_success "Story $last_story_id completed! Moving to next story."
                echo ""

                # Track story completion timing (only when transitioning away from a completed story)
                if [ -n "$STORY_START_TIME" ]; then
                    story_end_time=$(get_timestamp)
                    story_duration=$((story_end_time - STORY_START_TIME))

                    # Get the last story's title
                    last_story_title=$(get_story_title "$last_story_id")

                    # Update stats file
                    local temp_stats=$(mktemp)
                    jq --arg id "$last_story_id" \
                       --arg title "$last_story_title" \
                       --argjson duration "$story_duration" \
                       --argjson iterations "$story_iteration" \
                       '.completed_stories += [{"id": $id, "title": $title, "duration": $duration, "iterations": $iterations}]' \
                       "$STATS_FILE" > "$temp_stats" && mv "$temp_stats" "$STATS_FILE"
                fi
            fi
            story_iteration=0
            consecutive_failures=0
            consecutive_quality_check_failures=0
            skip_quality_checks=false
            last_story_id="$current_story_id"
            STORY_START_TIME=$(get_timestamp)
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

        # Story header with title
        story_title=$(get_story_title "$current_story_id")
        log_info "Story: $current_story_id - $story_title"
        log_info "Iteration: $story_iteration/$MAX_ITERATIONS"

        # Story duration so far
        if [ -n "$STORY_START_TIME" ]; then
            current_time=$(get_timestamp)
            story_elapsed=$((current_time - STORY_START_TIME))
            echo -e "${BLUE}Story duration so far: $(format_duration $story_elapsed)${NC}"
        fi

        # Overall progress bar
        current_completed=$(count_completed_stories)
        total_stories=$(jq '.userStories | length' "$PRD_FILE")
        echo ""
        show_progress_bar $current_completed $total_stories

        # Time estimate
        session_elapsed=$(($(get_timestamp) - SESSION_START_TIME))
        show_time_estimate $current_completed $total_stories $session_elapsed

        echo "════════════════════════════════════════════════════════════"
        echo ""

        # Stage 2: Story Selection & Context Loading
        init_stage_display  # Reset timers for new iteration
        start_stage 2 "Story Selection & Context Loading"
        update_substage "Selected story" "passed" "$current_story_id"
        update_substage "Parse prd.json" "passed" "0m 0s"
        update_last_substage "Load context files" "passed" "0m 0s"
        complete_stage

        echo ""

        # Get prd.json passes snapshot before execution
        prd_snapshot_before=$(get_prd_passes_snapshot)

        # Create temporary file for output
        output_file=$(mktemp)

        # Create iteration-specific prompt (minimal - main instructions in CLAUDE.md)
        iteration_prompt=$(mktemp)

        if [ -f "$PROMPT_FILE" ]; then
            # Use existing CLAUDE.md (already comprehensive)
            cat "$PROMPT_FILE" > "$iteration_prompt"
        else
            # Fallback: concise inline instructions
            cat > "$iteration_prompt" <<'EOF'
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

        # Stage 3: Implementation
        start_stage 3 "Implementation"
        update_substage "Running Claude Code" "running" "$(get_elapsed_display)"

        # Run claude with retry logic for API errors
        # Skip all permission checks for autonomous operation
        # Safe for local development - all changes tracked by git
        claude_exit_code=$(retry_claude_command "$iteration_prompt" "$output_file")

        # Cleanup iteration prompt
        rm -f "$iteration_prompt"

        # Update Claude execution status
        if [ $claude_exit_code -eq 0 ]; then
            update_last_substage "Claude Code execution" "passed" "$(get_elapsed_display)"
        else
            update_last_substage "Claude Code execution" "failed" "$(get_elapsed_display)"
        fi
        complete_stage

        echo ""

        # Get prd.json passes snapshot after execution
        prd_snapshot_after=$(get_prd_passes_snapshot)

        # Determine iteration status
        iteration_status="unknown"
        is_quality_check_failure=false

        # Check if completion signal was found
        completion_signaled=false
        if grep -q "<promise>COMPLETE</promise>" "$output_file"; then
            completion_signaled=true
            # Verify completion by independently checking prd.json
            if verify_all_stories_complete; then
                # Verification passed - all stories are actually complete
                rm "$output_file"
                show_summary_report
                exit 0
            else
                # Verification failed - Claude signaled completion but stories remain
                incomplete_count=$(jq '[.userStories[] | select(.passes == false)] | length' "$PRD_FILE")
                echo ""
                log_warning "⚠ Claude signaled completion, but $incomplete_count stories remain incomplete"
                log_warning "Continuing with next story..."
                echo ""
                # Don't delete output_file yet - still needed for quality check analysis below
                # Don't exit - continue the loop to work on remaining stories
            fi
        fi

        # Stage 4: Quality Validation
        start_stage 4 "Quality Validation"
        parse_and_display_quality_checks "$output_file"
        complete_stage

        echo ""

        # Detect quality check failures
        quality_check_failed=$(detect_quality_check_failure "$output_file")

        # Stage 5: Progress Update
        start_stage 5 "Progress Update"
        update_substage "Checking prd.json progress" "running" ""

        # Check if actual progress was made (any story changed from passes:false to passes:true)
        if detect_prd_progress "$prd_snapshot_before" "$prd_snapshot_after"; then
            iteration_status="success"
            consecutive_failures=0
            consecutive_quality_check_failures=0
            update_last_substage "Story completed" "passed" "0m 0s"
            complete_stage
            echo ""
            log_success "Progress detected: story marked as complete in prd.json"
        elif [ "$quality_check_failed" = "true" ]; then
            iteration_status="quality_check_failed"
            is_quality_check_failure=true
            consecutive_failures=$((consecutive_failures + 1))
            consecutive_quality_check_failures=$((consecutive_quality_check_failures + 1))
            update_last_substage "Quality checks" "failed" "0m 0s"
            complete_stage
            echo ""
            log_error "Quality checks failed"
            show_quality_check_errors "$output_file"
        elif [ $claude_exit_code -ne 0 ]; then
            iteration_status="failed"
            consecutive_failures=$((consecutive_failures + 1))
            update_last_substage "Claude execution" "failed" "0m 0s"
            complete_stage
            echo ""
            log_error "Claude command failed with exit code: $claude_exit_code"
        else
            iteration_status="no_progress"
            consecutive_failures=$((consecutive_failures + 1))
            update_last_substage "No progress detected" "failed" "0m 0s"
            complete_stage
            echo ""
            log_warning "No progress detected: no story changed from passes:false to passes:true"
        fi

        rm "$output_file"

        # Log iteration result
        log_info "Iteration $story_iteration/$MAX_ITERATIONS - Story $current_story_id - Status: [$iteration_status]"

        # Check for consecutive failures
        # Use quality check threshold if it's a quality check failure, otherwise use 2
        failure_threshold=2
        if [ "$is_quality_check_failure" = "true" ]; then
            failure_threshold=$MAX_QUALITY_CHECK_FAILURES
            check_counter=$consecutive_quality_check_failures
        else
            failure_threshold=2
            check_counter=$consecutive_failures
        fi

        if [ $check_counter -ge $failure_threshold ]; then
            user_action=$(prompt_user_action "$current_story_id" "$check_counter" "$is_quality_check_failure")

            case "$user_action" in
                retry)
                    log_info "Retrying story $current_story_id..."
                    consecutive_failures=0  # Reset failure counter for fresh attempt
                    consecutive_quality_check_failures=0
                    ;;
                skip)
                    log_warning "Skipping story $current_story_id"

                    # Track skipped story
                    local temp_stats=$(mktemp)
                    jq --arg id "$current_story_id" \
                       --arg title "$(get_story_title "$current_story_id")" \
                       --arg reason "Skipped after $check_counter failures" \
                       '.failed_stories += [{"id": $id, "title": $title, "reason": $reason}]' \
                       "$STATS_FILE" > "$temp_stats" && mv "$temp_stats" "$STATS_FILE"

                    # Mark story as having issues in a comment (preserve passes: false)
                    # Just move to next story by continuing loop
                    last_story_id=""  # Force story change detection
                    consecutive_failures=0
                    consecutive_quality_check_failures=0
                    continue
                    ;;
                skip_checks)
                    log_warning "Skipping quality checks for story $current_story_id (not recommended!)"
                    log_warning "This will allow commits without passing quality checks."
                    skip_quality_checks=true
                    consecutive_failures=0
                    consecutive_quality_check_failures=0
                    # Update prd.json to temporarily disable quality checks
                    jq '.qualityChecks = ["bash -c \"echo \\\"Quality checks skipped by user\\\"\""]' "$PRD_FILE" > "$PRD_FILE.tmp"
                    mv "$PRD_FILE.tmp" "$PRD_FILE"
                    log_warning "Quality checks disabled in prd.json - restore them before final commit!"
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
            show_summary_report
            log_info "Completed $stories_completed_this_run stories (target: $MAX_STORIES)"
            log_info "Run ./ralph-loop.sh again to continue with remaining stories."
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
