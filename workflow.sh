#!/bin/bash

# Claude Build Workflow - Main Orchestrator
# Guides users through the complete product development workflow

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STATE_FILE="$SCRIPT_DIR/.workflow-state"

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Phase definitions - compatible with Bash 3.2+
get_phase_name() {
    case $1 in
        0) echo "Setup" ;;
        1) echo "Discovery Interview" ;;
        2) echo "Generate PRD" ;;
        3) echo "Architecture Planning" ;;
        4) echo "Edge Case Analysis" ;;
        5) echo "Story Quality Validation" ;;
        6) echo "Build" ;;
        *) echo "Unknown" ;;
    esac
}

get_phase_file() {
    case $1 in
        1) echo "tasks/interview-notes.md" ;;
        2) echo "tasks/prd.md" ;;
        3) echo "tasks/architecture.md" ;;
        4) echo "tasks/prd.md" ;;
        5) echo "tasks/story-quality-report.md" ;;
        6) echo "prd.json" ;;
        *) echo "" ;;
    esac
}

# Functions
print_header() {
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo -e "${BLUE}$1${NC}"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

get_current_phase() {
    if [ -f "$STATE_FILE" ]; then
        cat "$STATE_FILE"
    else
        echo "0"
    fi
}

set_current_phase() {
    echo "$1" > "$STATE_FILE"
}

check_prerequisites() {
    print_header "Checking Prerequisites"

    local all_good=true

    # Check git
    if command -v git &> /dev/null; then
        print_success "git installed"
    else
        print_error "git not installed. Please install git."
        all_good=false
    fi

    # Check jq
    if command -v jq &> /dev/null; then
        print_success "jq installed"
    else
        print_warning "jq not installed. Required for phase 6. Install with: brew install jq"
    fi

    # Check if in git repo
    if git rev-parse --git-dir > /dev/null 2>&1; then
        print_success "Git repository initialized"
    else
        print_warning "Not in a git repository. Run ./one-time-setup.sh first."
    fi

    # Check directories
    if [ -d "$SCRIPT_DIR/skills" ] && [ -d "$SCRIPT_DIR/phases" ] && [ -d "$SCRIPT_DIR/tasks" ]; then
        print_success "Workflow directories exist"
    else
        print_error "Workflow directories missing. Run ./one-time-setup.sh first."
        all_good=false
    fi

    if [ "$all_good" = false ]; then
        echo ""
        print_error "Prerequisites not met. Please fix the issues above."
        exit 1
    fi

    echo ""
}

show_workflow_overview() {
    print_header "Claude Build Workflow"

    cat <<'EOF'
This workflow guides you through building a complete product from idea to code:

  Phase 1: Discovery Interview
    └─ Interactive questions to understand your product vision
    └─ Output: tasks/interview-notes.md

  Phase 2: Generate PRD
    └─ Transform interview notes into detailed requirements
    └─ Output: tasks/prd.md

  Phase 3: Architecture Planning
    └─ Design technical architecture and tech stack
    └─ Output: tasks/architecture.md

  Phase 4: Edge Case Analysis
    └─ Identify edge cases across 7 categories
    └─ Output: Updated tasks/prd.md

  Phase 5: Story Quality Validation
    └─ Validate stories are ready for autonomous building
    └─ Output: tasks/story-quality-report.md

  Phase 6: Build
    └─ Convert PRD to JSON and launch Ralph autonomous build loop
    └─ Output: Complete working application

Each phase builds on the previous one. You can resume at any time.
EOF

    echo ""
}

show_progress() {
    local current_phase=$(get_current_phase)

    print_header "Workflow Progress"

    for i in {0..6}; do
        local phase_name=$(get_phase_name $i)
        local status=""

        if [ $i -lt $current_phase ]; then
            status="${GREEN}✓ Complete${NC}"
        elif [ $i -eq $current_phase ]; then
            status="${YELLOW}▶ Current${NC}"
        else
            status="  Pending"
        fi

        echo -e "  Phase $i: $phase_name - $status"
    done

    echo ""
}

run_phase() {
    local phase=$1
    local phase_name=$(get_phase_name $phase)

    print_header "Phase $phase: $phase_name"

    case $phase in
        0)
            # Setup phase
            if [ ! -f "$SCRIPT_DIR/one-time-setup.sh" ]; then
                print_error "one-time-setup.sh not found"
                exit 1
            fi
            bash "$SCRIPT_DIR/one-time-setup.sh"
            set_current_phase 1
            ;;
        1|2|3|4|5|6)
            # Run phase script
            local script="$SCRIPT_DIR/phases/$phase-*.sh"
            script=$(ls $script 2>/dev/null | head -1)

            if [ -f "$script" ]; then
                bash "$script"

                echo ""
                read -p "Has phase $phase been completed? (y/n): " -r
                echo ""

                if [[ $REPLY =~ ^[Yy]$ ]]; then
                    set_current_phase $((phase + 1))
                    print_success "Phase $phase marked complete"

                    # Check if output file exists
                    local expected_file=$(get_phase_file $phase)
                    if [ -n "$expected_file" ] && [ ! -f "$SCRIPT_DIR/$expected_file" ]; then
                        print_warning "Expected output file not found: $expected_file"
                        echo "Make sure to create this file before proceeding to the next phase."
                    fi
                else
                    echo "Phase $phase not marked complete. You can resume later by running ./workflow.sh"
                fi
            else
                print_error "Phase script not found: phases/$phase-*.sh"
                exit 1
            fi
            ;;
        *)
            print_error "Unknown phase: $phase"
            exit 1
            ;;
    esac

    echo ""
}

main() {
    # Check prerequisites
    check_prerequisites

    # Show overview
    show_workflow_overview

    # Show progress
    show_progress

    # Get current phase
    local current_phase=$(get_current_phase)

    # If workflow is complete
    if [ $current_phase -ge 7 ]; then
        print_header "Workflow Complete!"
        echo "All phases have been completed."
        echo ""
        echo "Your product should now be built or in the build process."
        echo ""
        echo "To start over, delete .workflow-state and run ./workflow.sh again"
        echo ""
        exit 0
    fi

    # Ask user what to do
    echo "Current phase: Phase $current_phase - $(get_phase_name $current_phase)"
    echo ""
    echo "Options:"
    echo "  1. Continue with current phase"
    echo "  2. Skip to specific phase"
    echo "  3. Reset workflow (start over)"
    echo "  4. Exit"
    echo ""

    read -p "Choose an option (1-4): " -r choice
    echo ""

    case $choice in
        1)
            run_phase $current_phase
            ;;
        2)
            echo "Available phases:"
            for i in {0..6}; do
                echo "  $i - $(get_phase_name $i)"
            done
            echo ""
            read -p "Enter phase number (0-6): " -r phase_num

            if [[ $phase_num =~ ^[0-6]$ ]]; then
                set_current_phase $phase_num
                run_phase $phase_num
            else
                print_error "Invalid phase number"
                exit 1
            fi
            ;;
        3)
            echo "This will reset the workflow state."
            read -p "Are you sure? (y/n): " -r

            if [[ $REPLY =~ ^[Yy]$ ]]; then
                rm -f "$STATE_FILE"
                print_success "Workflow reset"
                echo "Run ./workflow.sh to start over"
            fi
            ;;
        4)
            echo "Exiting. Run ./workflow.sh to resume later."
            exit 0
            ;;
        *)
            print_error "Invalid option"
            exit 1
            ;;
    esac
}

# Run main
main
