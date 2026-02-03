#!/bin/bash

# Fetch React Best Practices from Vercel
# Handles network failures gracefully with fallbacks

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
CACHE_DIR="$PROJECT_ROOT/.skill-cache"
SKILLS_DIR="$PROJECT_ROOT/skills/react-best-practices"

# Color codes
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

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

print_header() {
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo -e "${BLUE}$1${NC}"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
}

# Vercel React best practices URL
VERCEL_GUIDE_URL="https://vercel.com/guides/react-best-practices"
CACHE_FILE="$CACHE_DIR/react-best-practices-vercel.html"

# Check network connectivity
check_network() {
    if ping -c 1 -W 2 vercel.com &> /dev/null; then
        return 0
    else
        return 1
    fi
}

# Fetch from Vercel with retry
fetch_from_vercel() {
    local max_retries=3
    local retry_count=0

    mkdir -p "$CACHE_DIR"

    while [ $retry_count -lt $max_retries ]; do
        print_info "Attempting to fetch from Vercel (attempt $((retry_count + 1))/$max_retries)..."

        if curl -fsSL --connect-timeout 10 --max-time 30 "$VERCEL_GUIDE_URL" -o "$CACHE_FILE" 2>/dev/null; then
            print_success "Successfully fetched React best practices from Vercel"
            return 0
        fi

        retry_count=$((retry_count + 1))
        if [ $retry_count -lt $max_retries ]; then
            print_warning "Fetch failed, retrying in 2 seconds..."
            sleep 2
        fi
    done

    return 1
}

# Check if SKILL.md already exists
use_existing_skill() {
    if [ -f "$SKILLS_DIR/SKILL.md" ]; then
        print_warning "React best practices SKILL.md already exists"
        return 0
    fi
    return 1
}

# Use cached version
use_cached_version() {
    if [ -f "$CACHE_FILE" ]; then
        print_success "Using cached version of React best practices"
        return 0
    fi
    return 1
}

# Prompt user for action
prompt_user_action() {
    echo ""
    print_error "Unable to fetch React best practices from Vercel"
    echo ""
    echo "The Vercel guide may be temporarily unavailable or you may be offline."
    echo ""
    echo "Options:"
    echo "  1) Retry fetching from Vercel"
    echo "  2) Use existing local SKILL.md (if available)"
    echo "  3) Provide path to local React best practices file"
    echo "  4) Skip React best practices integration"
    echo "  5) Abort"
    echo ""
    read -p "Choose an option (1-5): " choice

    case $choice in
        1)
            return 0  # Retry
            ;;
        2)
            if use_existing_skill; then
                print_success "Using existing SKILL.md file"
                return 2  # Success
            else
                print_error "No existing SKILL.md found"
                return 1  # Try again
            fi
            ;;
        3)
            read -p "Enter path to local React best practices file: " local_path
            if [ -f "$local_path" ]; then
                mkdir -p "$SKILLS_DIR"
                cp "$local_path" "$SKILLS_DIR/SKILL.md"
                print_success "Installed from local file"
                return 2  # Success
            else
                print_error "File does not exist: $local_path"
                return 1  # Try again
            fi
            ;;
        4)
            print_warning "Skipping React best practices integration"
            return 3  # Skip
            ;;
        5)
            print_error "Setup aborted by user"
            exit 1
            ;;
        *)
            print_error "Invalid option"
            return 1  # Try again
            ;;
    esac
}

# Main function
main() {
    print_header "Fetching React Best Practices from Vercel"

    # Check if skill already exists
    if use_existing_skill; then
        read -p "Update existing React best practices? (y/n): " update
        if [ "$update" != "y" ]; then
            print_info "Keeping existing React best practices"
            exit 0
        fi
    fi

    # Check network connectivity
    if ! check_network; then
        print_warning "No network connectivity detected"

        # Try to use cached version
        if use_cached_version; then
            print_info "Working offline with cached data"
        else
            print_error "No cached version available and no network"
            prompt_user_action
            exit $?
        fi
    else
        # Try to fetch from Vercel
        if ! fetch_from_vercel; then
            # Fetch failed, try cached version
            if use_cached_version; then
                print_warning "Using cached version as fallback"
            else
                # No cache, prompt user
                while true; do
                    prompt_user_action
                    result=$?

                    case $result in
                        0)  # Retry
                            fetch_from_vercel && break
                            ;;
                        2)  # Success via local file
                            break
                            ;;
                        3)  # Skip
                            exit 0
                            ;;
                        *)  # Error, loop again
                            continue
                            ;;
                    esac
                done
            fi
        fi
    fi

    print_success "React best practices setup complete"
    echo ""
    print_info "Note: The cached HTML is stored in: $CACHE_FILE"
    print_info "Skill documentation is in: $SKILLS_DIR/SKILL.md"
    echo ""
}

# Show usage if help flag
if [ "$1" = "-h" ] || [ "$1" = "--help" ]; then
    echo "Usage: $0"
    echo ""
    echo "Fetches React best practices from Vercel with network failure resilience."
    echo ""
    echo "Features:"
    echo "  - Automatic retry on network failure (3 attempts)"
    echo "  - Fallback to cached version if available"
    echo "  - Interactive prompts for manual intervention"
    echo "  - Works offline with previously cached data"
    echo ""
    echo "Cache location: $CACHE_FILE"
    echo "Skill location: $SKILLS_DIR/SKILL.md"
    echo ""
    exit 0
fi

main
