#!/bin/bash
# Stage Display Library for Ralph Loop
#
# Provides hierarchical stage display with split work/wait timers
# for real-time progress visibility during autonomous iterations.

set -euo pipefail

# Global stage tracking variables
CURRENT_STAGE=""
STAGE_NUM=0
STAGE_START_TIME=0
WORK_ELAPSED=0
WAIT_ELAPSED=0
TIMER_MODE="work"  # "work" or "wait"

# Terminal capabilities detection
SUPPORTS_UTF8=true
if ! locale | grep -qi "utf"; then
    SUPPORTS_UTF8=false
fi

# Initialize stage display system
init_stage_display() {
    CURRENT_STAGE=""
    STAGE_NUM=0
    STAGE_START_TIME=$(date +%s)
    WORK_ELAPSED=0
    WAIT_ELAPSED=0
    TIMER_MODE="work"
}

# Start a new main stage
# Usage: start_stage <stage_number> <stage_name>
start_stage() {
    local stage_num=$1
    local stage_name=$2

    CURRENT_STAGE="$stage_name"
    STAGE_NUM=$stage_num
    STAGE_START_TIME=$(date +%s)

    # Reset timers for new stage
    WORK_ELAPSED=0
    WAIT_ELAPSED=0
    TIMER_MODE="work"

    echo ""
    log_info "Stage $stage_num/5: $stage_name"
}

# Update sub-stage status
# Usage: update_substage <substage_name> <status> <elapsed_time>
# Status: "running", "passed", "failed", "skipped"
update_substage() {
    local substage_name=$1
    local status=$2
    local elapsed=$3

    local icon
    if [ "$SUPPORTS_UTF8" = true ]; then
        case $status in
            running) icon="⟳" ;;
            passed) icon="✓" ;;
            failed) icon="✗" ;;
            skipped) icon="○" ;;
            *) icon="▶" ;;
        esac
    else
        # ASCII fallback
        case $status in
            running) icon=">" ;;
            passed) icon="+" ;;
            failed) icon="-" ;;
            skipped) icon="o" ;;
            *) icon=">" ;;
        esac
    fi

    # Tree character selection
    local tree_char
    if [ "$SUPPORTS_UTF8" = true ]; then
        tree_char="├─"
    else
        tree_char="|"
    fi

    # Format output
    if [ -n "$elapsed" ]; then
        echo "  $tree_char $substage_name: $icon $status ($elapsed)"
    else
        echo "  $tree_char $substage_name: $icon $status"
    fi
}

# Last substage with different tree character
# Usage: update_last_substage <substage_name> <status> <elapsed_time>
update_last_substage() {
    local substage_name=$1
    local status=$2
    local elapsed=$3

    local icon
    if [ "$SUPPORTS_UTF8" = true ]; then
        case $status in
            running) icon="⟳" ;;
            passed) icon="✓" ;;
            failed) icon="✗" ;;
            skipped) icon="○" ;;
            *) icon="▶" ;;
        esac
    else
        # ASCII fallback
        case $status in
            running) icon=">" ;;
            passed) icon="+" ;;
            failed) icon="-" ;;
            skipped) icon="o" ;;
            *) icon=">" ;;
        esac
    fi

    # Last tree character
    local tree_char
    if [ "$SUPPORTS_UTF8" = true ]; then
        tree_char="└─"
    else
        tree_char="\`"
    fi

    # Format output
    if [ -n "$elapsed" ]; then
        echo "  $tree_char $substage_name: $icon $status ($elapsed)"
    else
        echo "  $tree_char $substage_name: $icon $status"
    fi
}

# Switch timer from work mode to wait mode
# Call this when entering wait periods (API retries, user prompts, sleeps)
switch_to_wait_mode() {
    if [ "$TIMER_MODE" = "work" ]; then
        local now=$(date +%s)
        WORK_ELAPSED=$((WORK_ELAPSED + now - STAGE_START_TIME))
        TIMER_MODE="wait"
        STAGE_START_TIME=$now
    fi
}

# Switch timer from wait mode to work mode
# Call this when resuming work after wait periods
switch_to_work_mode() {
    if [ "$TIMER_MODE" = "wait" ]; then
        local now=$(date +%s)
        WAIT_ELAPSED=$((WAIT_ELAPSED + now - STAGE_START_TIME))
        TIMER_MODE="work"
        STAGE_START_TIME=$now
    fi
}

# Get current elapsed time display with work/wait split
# Returns: "Work: Xm Ys | Wait: Am Bs" or just "Work: Xm Ys" if no wait time
get_elapsed_display() {
    local now=$(date +%s)
    local current_elapsed=0

    # Calculate current work time
    if [ "$TIMER_MODE" = "work" ]; then
        current_elapsed=$((WORK_ELAPSED + now - STAGE_START_TIME))
    else
        current_elapsed=$WORK_ELAPSED
    fi

    # Format work time
    local work_display="Work: $(format_duration $current_elapsed)"

    # Add wait time if any
    local total_wait=$WAIT_ELAPSED
    if [ "$TIMER_MODE" = "wait" ]; then
        total_wait=$((WAIT_ELAPSED + now - STAGE_START_TIME))
    fi

    if [ $total_wait -gt 0 ]; then
        echo "$work_display | Wait: $(format_duration $total_wait)"
    else
        echo "$work_display"
    fi
}

# Get total elapsed time for current stage (work + wait)
get_stage_total_time() {
    local now=$(date +%s)
    echo $((WORK_ELAPSED + WAIT_ELAPSED + now - STAGE_START_TIME))
}

# Mark stage as complete with final timing
complete_stage() {
    local total_time=$(get_stage_total_time)
    local duration=$(format_duration $total_time)
    log_success "Stage $STAGE_NUM/5: $CURRENT_STAGE complete ($duration)"
}
