#!/bin/bash

# Check Tool - System state checking with subcommand interface
# Consolidates: check-dependencies.sh, check-disk-space.sh, check-progress-size.sh

set -euo pipefail

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# ============================================================================
# Common Variables
# ============================================================================

# Track if any dependencies are missing (for dependencies subcommand)
MISSING_DEPS=()

# ============================================================================
# Common Helper Functions
# ============================================================================

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ $1${NC}"
}

# ============================================================================
# Dependencies Subcommand Functions
# ============================================================================

# Check if a command exists
check_command() {
    local cmd="$1"
    local desc="$2"
    local install_hint="$3"
    local required="${4:-true}"

    if command -v "$cmd" &> /dev/null; then
        print_success "$desc is installed"
        return 0
    else
        if [ "$required" = "true" ]; then
            print_error "$desc is NOT installed (required)"
            if [ -n "$install_hint" ]; then
                echo "   Install: $install_hint"
            fi
            MISSING_DEPS+=("$cmd")
            return 1
        else
            print_warning "$desc is not installed (optional)"
            if [ -n "$install_hint" ]; then
                echo "   Install: $install_hint"
            fi
            return 2
        fi
    fi
}

# Check for git
check_git() {
    check_command "git" "Git" "https://git-scm.com/downloads" true
}

# Check for jq (JSON processor)
check_jq() {
    local required="${1:-true}"
    check_command "jq" "jq (JSON processor)" "brew install jq (macOS) or apt-get install jq (Linux)" "$required"
}

# Check for Claude Code CLI
check_claude() {
    if command -v claude &> /dev/null; then
        print_success "Claude Code CLI is installed"
        return 0
    else
        print_error "Claude Code CLI is NOT installed (required)"
        echo "   Install from: https://github.com/anthropics/claude-code"
        MISSING_DEPS+=("claude")
        return 1
    fi
}

# Check for Node.js and npm
check_node() {
    local required="${1:-false}"

    if command -v node &> /dev/null; then
        local version=$(node --version)
        print_success "Node.js is installed ($version)"

        if command -v npm &> /dev/null; then
            local npm_version=$(npm --version)
            print_success "npm is installed ($npm_version)"
        else
            if [ "$required" = "true" ]; then
                print_error "npm is NOT installed (required)"
                MISSING_DEPS+=("npm")
            else
                print_warning "npm is not installed"
            fi
        fi
        return 0
    else
        if [ "$required" = "true" ]; then
            print_error "Node.js is NOT installed (required)"
            echo "   Install from: https://nodejs.org/"
            MISSING_DEPS+=("node")
            return 1
        else
            print_warning "Node.js is not installed (optional)"
            echo "   Install from: https://nodejs.org/"
            return 2
        fi
    fi
}

# Check for Python and pip
check_python() {
    local required="${1:-false}"

    if command -v python3 &> /dev/null; then
        local version=$(python3 --version)
        print_success "Python 3 is installed ($version)"

        if command -v pip3 &> /dev/null; then
            local pip_version=$(pip3 --version)
            print_success "pip3 is installed ($pip_version)"
        else
            if [ "$required" = "true" ]; then
                print_error "pip3 is NOT installed (required)"
                MISSING_DEPS+=("pip3")
            else
                print_warning "pip3 is not installed"
            fi
        fi
        return 0
    else
        if [ "$required" = "true" ]; then
            print_error "Python 3 is NOT installed (required)"
            echo "   Install from: https://www.python.org/downloads/"
            MISSING_DEPS+=("python3")
            return 1
        else
            print_warning "Python 3 is not installed (optional)"
            echo "   Install from: https://www.python.org/downloads/"
            return 2
        fi
    fi
}

# Check for Chrome browser
check_chrome() {
    local required="${1:-false}"

    if [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS
        if [ -d "/Applications/Google Chrome.app" ]; then
            print_success "Google Chrome is installed"
            return 0
        fi
    elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
        # Linux
        if command -v google-chrome &> /dev/null || command -v chromium-browser &> /dev/null; then
            print_success "Chrome/Chromium is installed"
            return 0
        fi
    fi

    if [ "$required" = "true" ]; then
        print_error "Google Chrome is NOT installed (required for agent-browser)"
        echo "   Download from: https://www.google.com/chrome/"
        MISSING_DEPS+=("chrome")
        return 1
    else
        print_warning "Google Chrome is not installed (required for agent-browser skill)"
        echo "   Download from: https://www.google.com/chrome/"
        return 2
    fi
}

# Check for shellcheck
check_shellcheck() {
    check_command "shellcheck" "ShellCheck (bash linter)" "brew install shellcheck (macOS) or apt-get install shellcheck (Linux)" false
}

# Check tech stack specific dependencies
check_tech_stack_deps() {
    local tech_stack="$1"

    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "Checking tech stack dependencies: $tech_stack"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""

    case "$tech_stack" in
        "node"|"typescript"|"react"|"nextjs")
            check_node true
            ;;
        "python")
            check_python true
            ;;
        "go")
            check_command "go" "Go" "https://go.dev/doc/install" true
            ;;
        "documentation"|"research"|"agnostic")
            # No specific tech dependencies
            print_info "No tech-specific dependencies required for $tech_stack"
            ;;
        *)
            print_warning "Unknown tech stack: $tech_stack"
            ;;
    esac
}

# Check quality check tool dependencies
check_quality_check_deps() {
    local check_cmd="$1"

    # Extract the base command (first word)
    local base_cmd=$(echo "$check_cmd" | awk '{print $1}')

    # Skip bash and other shell built-ins
    if [ "$base_cmd" = "bash" ] || [ "$base_cmd" = "sh" ]; then
        return 0
    fi

    # Check if the command exists
    if ! command -v "$base_cmd" &> /dev/null; then
        print_warning "Quality check dependency missing: $base_cmd"
        echo "   Required for: $check_cmd"
        return 1
    fi

    return 0
}

# Summary function
print_dependency_summary() {
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

    if [ ${#MISSING_DEPS[@]} -eq 0 ]; then
        echo -e "${GREEN}✓ All required dependencies are installed!${NC}"
    else
        echo -e "${RED}✗ Missing ${#MISSING_DEPS[@]} required dependencies:${NC}"
        for dep in "${MISSING_DEPS[@]}"; do
            echo "  - $dep"
        done
        echo ""
        echo "Please install the missing dependencies and try again."
        echo "Set SKIP_DEPENDENCY_CHECK=1 to skip (not recommended)."
    fi

    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
}

# Check if user wants to skip dependency checks
should_skip_checks() {
    if [ "${SKIP_DEPENDENCY_CHECK:-0}" = "1" ]; then
        print_warning "Skipping dependency checks (SKIP_DEPENDENCY_CHECK=1)"
        echo ""
        return 0
    fi
    return 1
}

# Main dependency check function
check_all_core_dependencies() {
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "Checking Core Dependencies"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""

    check_git
    check_jq true
    check_claude
    check_shellcheck

    print_dependency_summary

    if [ ${#MISSING_DEPS[@]} -gt 0 ]; then
        return 1
    fi

    return 0
}

# ============================================================================
# Disk Space Subcommand Functions
# ============================================================================

# Thresholds in MB
WARN_THRESHOLD_MB=100
ERROR_THRESHOLD_MB=50

# Get available disk space in current directory
get_available_space_mb() {
    if [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS: df returns 512-byte blocks, convert to MB
        df -k . | awk 'NR==2 {print int($4/1024)}'
    else
        # Linux: df -BM returns megabytes
        df -BM . | awk 'NR==2 {gsub(/M/,""); print int($4)}'
    fi
}

cmd_disk() {
    # Get available space
    local available_mb=$(get_available_space_mb)

    # Check thresholds
    if [ "$available_mb" -lt "$ERROR_THRESHOLD_MB" ]; then
        echo -e "${RED}✗ ERROR: Critically low disk space!${NC}"
        echo ""
        echo "Available: ${available_mb}MB"
        echo "Minimum required: ${ERROR_THRESHOLD_MB}MB"
        echo ""
        echo "Please free up disk space before continuing the build."
        echo "Actions you can take:"
        echo "  - Delete temporary files and caches"
        echo "  - Remove old build artifacts"
        echo "  - Archive or delete old projects"
        echo "  - Run: ./lib/learning.sh consolidate (if progress.txt is large)"
        echo ""
        exit 1
    elif [ "$available_mb" -lt "$WARN_THRESHOLD_MB" ]; then
        echo -e "${YELLOW}⚠ WARNING: Low disk space${NC}"
        echo ""
        echo "Available: ${available_mb}MB"
        echo "Recommended minimum: ${WARN_THRESHOLD_MB}MB"
        echo ""
        echo "Consider freeing up disk space before starting long builds."
        echo ""
        exit 0
    fi

    # Disk space is adequate
    print_success "Disk space is adequate (${available_mb}MB available)"
    exit 0
}

# ============================================================================
# Progress Size Subcommand Functions
# ============================================================================

PROGRESS_FILE="progress.txt"
PROGRESS_WARN_SIZE_MB=1
PROGRESS_ERROR_SIZE_MB=5

cmd_progress() {
    # Get file size in bytes
    if [[ "$OSTYPE" == "darwin"* ]]; then
        file_size=$(stat -f%z "$PROGRESS_FILE" 2>/dev/null || echo "0")
    else
        file_size=$(stat -c%s "$PROGRESS_FILE" 2>/dev/null || echo "0")
    fi

    # Convert to MB
    size_mb=$((file_size / 1024 / 1024))

    # Check thresholds
    if [ $size_mb -ge $PROGRESS_ERROR_SIZE_MB ]; then
        echo -e "${RED}✗ ERROR: progress.txt is ${size_mb}MB (threshold: ${PROGRESS_ERROR_SIZE_MB}MB)${NC}"
        echo ""
        echo "The progress file is too large and will cause excessive token usage."
        echo "Please run consolidation immediately:"
        echo "  ./lib/learning.sh consolidate"
        echo ""
        exit 1
    elif [ $size_mb -ge $PROGRESS_WARN_SIZE_MB ]; then
        echo -e "${YELLOW}⚠ WARNING: progress.txt is ${size_mb}MB (threshold: ${PROGRESS_WARN_SIZE_MB}MB)${NC}"
        echo ""
        echo "Consider running consolidation to reduce token usage:"
        echo "  ./lib/learning.sh consolidate"
        echo ""
        exit 0
    fi

    # Size is OK
    print_success "progress.txt size is OK (${size_mb}MB)"
    exit 0
}

# ============================================================================
# Dependencies Subcommand
# ============================================================================

cmd_dependencies() {
    if should_skip_checks; then
        exit 0
    fi

    check_all_core_dependencies

    if [ ${#MISSING_DEPS[@]} -gt 0 ]; then
        exit 1
    fi

    exit 0
}

# ============================================================================
# Help Message
# ============================================================================

show_help() {
    cat << EOF
${BLUE}═══════════════════════════════════════════════════════════${NC}
${BLUE}  System Check Tool${NC}
${BLUE}═══════════════════════════════════════════════════════════${NC}

Usage: ./lib/check.sh <subcommand>

Subcommands:
  dependencies - Check for required dependencies (git, jq, Claude Code, etc.)
  disk         - Check available disk space
  progress     - Check progress.txt file size
  --help, -h   - Show this help message

Examples:
  ./lib/check.sh dependencies
  ./lib/check.sh disk
  ./lib/check.sh progress

This tool consolidates check-dependencies.sh, check-disk-space.sh, and
check-progress-size.sh into a single script with subcommands.
EOF
}

# ============================================================================
# Main Dispatch
# ============================================================================

main() {
    local subcommand="${1:-}"

    case "$subcommand" in
        dependencies)
            cmd_dependencies
            ;;
        disk)
            cmd_disk
            ;;
        progress)
            cmd_progress
            ;;
        --help|-h|help|"")
            show_help
            exit 0
            ;;
        *)
            echo -e "${RED}Error: Unknown subcommand '$subcommand'${NC}"
            echo ""
            show_help
            exit 1
            ;;
    esac
}

# Run main if script is executed (not sourced)
if [ "${BASH_SOURCE[0]}" = "${0}" ]; then
    main "$@"
fi
