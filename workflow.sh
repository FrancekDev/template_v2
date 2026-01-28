#!/bin/bash

# Claude Build Workflow - Main Orchestrator
# Guides users through the complete product development workflow

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STATE_FILE="$SCRIPT_DIR/.workflow-state"
CONFIG_FILE="$SCRIPT_DIR/.template-config"
LOCK_FILE="$SCRIPT_DIR/.workflow.lock"

# Source validation library
source "$SCRIPT_DIR/lib/validate-state.sh"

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
        # Validate state file before reading
        if ! validate_workflow_state "$STATE_FILE" 2>/dev/null; then
            # Invalid state - return 0 and let main() handle recovery
            echo "0"
            return
        fi
        cat "$STATE_FILE"
    else
        echo "0"
    fi
}

set_current_phase() {
    # Create backup before modifying (silently)
    backup_state_files >/dev/null 2>&1 || true
    echo "$1" > "$STATE_FILE"
}

get_tech_stack() {
    if [ -f "$CONFIG_FILE" ]; then
        grep "^TECH_STACK=" "$CONFIG_FILE" 2>/dev/null | cut -d'=' -f2 || echo ""
    else
        echo ""
    fi
}

get_project_name() {
    if [ -f "$CONFIG_FILE" ]; then
        grep "^PROJECT_NAME=" "$CONFIG_FILE" 2>/dev/null | cut -d'=' -f2 || echo ""
    else
        echo ""
    fi
}

get_quality_checks() {
    local tech_stack=$(get_tech_stack)

    case $tech_stack in
        nodejs)
            echo '["npm run typecheck", "npm run lint", "npm test"]'
            ;;
        python)
            echo '["python -m mypy .", "python -m pylint .", "pytest"]'
            ;;
        react)
            echo '["npm run typecheck", "npm run lint", "npm test"]'
            ;;
        go)
            echo '["go vet ./...", "go test ./..."]'
            ;;
        documentation)
            echo '["bash -c \"[ -f README.md ] && echo \\\"README exists\\\" || exit 1\""]'
            ;;
        research)
            echo '["bash -c \"echo \\\"No quality checks for research projects\\\"\""]'
            ;;
        agnostic|*)
            echo '["bash -c \"echo \\\"No quality checks configured\\\"\""]'
            ;;
    esac
}

save_config() {
    local tech_stack=$1
    local project_name=$2

    # Create backup before modifying (silently)
    backup_state_files >/dev/null 2>&1 || true

    cat > "$CONFIG_FILE" <<EOF
# Template Configuration
# Generated on $(date)

TECH_STACK=$tech_stack
PROJECT_NAME=$project_name
EOF
}

select_tech_stack() {
    print_header "Tech Stack Selection"

    local current_stack=$(get_tech_stack)

    if [ -n "$current_stack" ]; then
        echo "Current tech stack: $current_stack"
        echo ""
        read -p "Do you want to change it? (y/n): " -r
        echo ""
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            return 0
        fi
    fi

    echo "Select your project's tech stack:"
    echo ""
    echo "  1. Node.js/TypeScript"
    echo "  2. Python"
    echo "  3. React/Next.js"
    echo "  4. Go"
    echo "  5. Documentation"
    echo "  6. Research/Data Analysis"
    echo "  7. Other/Agnostic"
    echo ""

    read -p "Choose option (1-7): " -r choice
    echo ""

    local tech_stack=""
    case $choice in
        1) tech_stack="nodejs" ;;
        2) tech_stack="python" ;;
        3) tech_stack="react" ;;
        4) tech_stack="go" ;;
        5) tech_stack="documentation" ;;
        6) tech_stack="research" ;;
        7) tech_stack="agnostic" ;;
        *)
            print_error "Invalid option"
            return 1
            ;;
    esac

    # Get project name
    local current_name=$(get_project_name)
    local project_name=""

    if [ -n "$current_name" ]; then
        read -p "Project name [$current_name]: " -r project_name
        if [ -z "$project_name" ]; then
            project_name="$current_name"
        fi
    else
        read -p "Project name: " -r project_name
        if [ -z "$project_name" ]; then
            project_name="My Project"
        fi
    fi

    # Save configuration
    save_config "$tech_stack" "$project_name"

    print_success "Configuration saved"
    echo ""
    echo "Tech Stack: $tech_stack"
    echo "Project Name: $project_name"
    echo ""

    # Show relevant quality checks
    print_header "Quality Checks for $tech_stack"
    case $tech_stack in
        nodejs)
            echo "Recommended quality checks:"
            echo "  • npm run typecheck  (TypeScript type checking)"
            echo "  • npm run lint       (ESLint)"
            echo "  • npm test           (Jest/Vitest)"
            ;;
        python)
            echo "Recommended quality checks:"
            echo "  • mypy .             (Type checking)"
            echo "  • pylint .           (Linting)"
            echo "  • pytest             (Testing)"
            ;;
        react)
            echo "Recommended quality checks:"
            echo "  • npm run typecheck  (TypeScript type checking)"
            echo "  • npm run lint       (ESLint with React rules)"
            echo "  • npm test           (Jest/Vitest)"
            ;;
        go)
            echo "Recommended quality checks:"
            echo "  • go vet ./...       (Go vet)"
            echo "  • go test ./...      (Go tests)"
            echo "  • golangci-lint run  (Linting)"
            ;;
        documentation)
            echo "Recommended quality checks:"
            echo "  • markdownlint       (Markdown linting)"
            echo "  • spell check        (Spelling)"
            ;;
        research)
            echo "Recommended quality checks:"
            echo "  • Data validation"
            echo "  • Report completeness checks"
            ;;
        agnostic)
            echo "No specific quality checks recommended."
            echo "Configure custom checks in prd.json as needed."
            ;;
    esac
    echo ""
    echo "Note: Quality checks will be configured in prd.json during Phase 6"
    echo ""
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

# Lock file management functions
cleanup_lock() {
    if [ -f "$LOCK_FILE" ]; then
        local lock_pid=$(cat "$LOCK_FILE" 2>/dev/null)
        if [ "$lock_pid" = "$$" ]; then
            rm -f "$LOCK_FILE"
        fi
    fi
}

check_lock_file() {
    if [ -f "$LOCK_FILE" ]; then
        local lock_pid=$(cat "$LOCK_FILE" 2>/dev/null)

        # Check if the process is still running
        if ps -p "$lock_pid" > /dev/null 2>&1; then
            print_error "Another workflow instance is already running (PID: $lock_pid)"
            echo ""
            echo "This could mean:"
            echo "  • Another terminal has the workflow running"
            echo "  • A workflow process was left running in the background"
            echo ""
            echo "Options:"
            echo "  1. Wait for the other process to finish"
            echo "  2. Stop the other process (kill $lock_pid)"
            echo "  3. Exit and check manually"
            echo ""
            return 1
        else
            # Stale lock file - process no longer exists
            print_warning "Found stale lock file (PID: $lock_pid no longer running)"
            echo ""
            read -p "Remove stale lock file and continue? (y/n): " -r
            echo ""

            if [[ $REPLY =~ ^[Yy]$ ]]; then
                rm -f "$LOCK_FILE"
                print_success "Stale lock file removed"
                echo ""
                return 0
            else
                print_error "Cannot proceed with existing lock file"
                return 1
            fi
        fi
    fi
    return 0
}

create_lock_file() {
    echo "$$" > "$LOCK_FILE"
}

# Trap handlers for cleanup on exit/interrupt
trap cleanup_lock EXIT
trap cleanup_lock INT
trap cleanup_lock TERM

main() {
    # Check for existing lock file
    if ! check_lock_file; then
        exit 1
    fi

    # Create lock file
    create_lock_file

    # Check prerequisites
    check_prerequisites

    # Validate state files and recover if needed
    if ! validate_and_recover; then
        print_error "Unable to recover from state file errors"
        exit 1
    fi

    # Check if tech stack is configured
    local tech_stack=$(get_tech_stack)
    if [ -z "$tech_stack" ]; then
        select_tech_stack || exit 1
    fi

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
    local tech_stack=$(get_tech_stack)
    local project_name=$(get_project_name)

    echo "Current phase: Phase $current_phase - $(get_phase_name $current_phase)"
    echo "Tech stack: $tech_stack"
    if [ -n "$project_name" ]; then
        echo "Project: $project_name"
    fi
    echo ""
    echo "Options:"
    echo "  1. Continue with current phase"
    echo "  2. Skip to specific phase"
    echo "  3. Change tech stack configuration"
    echo "  4. Reset workflow (start over)"
    echo "  5. Exit"
    echo ""

    read -p "Choose an option (1-5): " -r choice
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
            select_tech_stack || exit 1
            echo ""
            echo "Tech stack updated. Run ./workflow.sh to continue."
            ;;
        4)
            echo "This will reset the workflow state."
            read -p "Are you sure? (y/n): " -r

            if [[ $REPLY =~ ^[Yy]$ ]]; then
                rm -f "$STATE_FILE"
                print_success "Workflow reset"
                echo "Run ./workflow.sh to start over"
            fi
            ;;
        5)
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
