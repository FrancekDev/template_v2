#!/bin/bash

# Fetch Skill Script
# Downloads skills from external sources with network failure resilience

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
CACHE_DIR="$PROJECT_ROOT/.skill-cache"
SKILLS_DIR="$PROJECT_ROOT/skills"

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

# Check network connectivity
check_network() {
    if ping -c 1 -W 2 github.com &> /dev/null; then
        return 0
    else
        return 1
    fi
}

# Fetch from GitHub with retry
fetch_from_github() {
    local repo_url="$1"
    local skill_name="$2"
    local max_retries=3
    local retry_count=0

    while [ $retry_count -lt $max_retries ]; do
        print_info "Attempting to fetch from GitHub (attempt $((retry_count + 1))/$max_retries)..."

        if git clone --depth 1 "$repo_url" "$CACHE_DIR/$skill_name" 2>/dev/null; then
            print_success "Successfully fetched $skill_name from GitHub"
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

# Fetch from URL with retry
fetch_from_url() {
    local url="$1"
    local output_file="$2"
    local max_retries=3
    local retry_count=0

    while [ $retry_count -lt $max_retries ]; do
        print_info "Attempting to fetch from URL (attempt $((retry_count + 1))/$max_retries)..."

        if curl -fsSL --connect-timeout 10 --max-time 30 "$url" -o "$output_file" 2>/dev/null; then
            print_success "Successfully fetched from URL"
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

# Prompt user for action on network failure
prompt_user_action() {
    local skill_name="$1"

    echo ""
    print_error "Unable to fetch $skill_name from external source"
    echo ""
    echo "Options:"
    echo "  1) Retry fetching from network"
    echo "  2) Provide local path to skill files"
    echo "  3) Skip this skill (continue without it)"
    echo "  4) Abort setup"
    echo ""
    read -p "Choose an option (1-4): " choice

    case $choice in
        1)
            return 0  # Retry
            ;;
        2)
            read -p "Enter local path to skill files: " local_path
            if [ -d "$local_path" ]; then
                cp -r "$local_path" "$SKILLS_DIR/$skill_name"
                print_success "Skill installed from local path"
                return 2  # Success via local path
            else
                print_error "Path does not exist: $local_path"
                return 1  # Failure
            fi
            ;;
        3)
            print_warning "Skipping $skill_name"
            return 3  # Skip
            ;;
        4)
            print_error "Setup aborted by user"
            exit 1
            ;;
        *)
            print_error "Invalid option"
            return 1
            ;;
    esac
}

# Install skill from cache
install_from_cache() {
    local skill_name="$1"
    local cache_path="$CACHE_DIR/$skill_name"
    local install_path="$SKILLS_DIR/$skill_name"

    if [ -d "$cache_path" ]; then
        mkdir -p "$install_path"
        cp -r "$cache_path/"* "$install_path/"
        print_success "Installed $skill_name from cache"
        return 0
    else
        return 1
    fi
}

# Main fetch skill function
fetch_skill() {
    local skill_type="$1"  # "github" or "url"
    local source="$2"      # GitHub repo URL or file URL
    local skill_name="$3"  # Name for the skill

    print_header "Fetching Skill: $skill_name"

    # Create cache directory if it doesn't exist
    mkdir -p "$CACHE_DIR"
    mkdir -p "$SKILLS_DIR"

    # Check if skill already exists
    if [ -d "$SKILLS_DIR/$skill_name" ]; then
        print_warning "Skill already exists: $skill_name"
        read -p "Overwrite existing skill? (y/n): " overwrite
        if [ "$overwrite" != "y" ]; then
            print_info "Keeping existing skill"
            return 0
        fi
        rm -rf "${SKILLS_DIR:?}/${skill_name:?}"
    fi

    # Try to use cached version if network is unavailable
    if ! check_network; then
        print_warning "No network connectivity detected"

        if install_from_cache "$skill_name"; then
            return 0
        else
            print_error "No cached version available"
            prompt_user_action "$skill_name"
            return $?
        fi
    fi

    # Fetch from source
    local fetch_success=false

    if [ "$skill_type" = "github" ]; then
        if fetch_from_github "$source" "$skill_name"; then
            install_from_cache "$skill_name"
            fetch_success=true
        fi
    elif [ "$skill_type" = "url" ]; then
        local temp_file="$CACHE_DIR/$skill_name.tmp"
        if fetch_from_url "$source" "$temp_file"; then
            mkdir -p "$SKILLS_DIR/$skill_name"
            mv "$temp_file" "$SKILLS_DIR/$skill_name/SKILL.md"
            print_success "Installed $skill_name"
            fetch_success=true
        fi
    else
        print_error "Invalid skill type: $skill_type"
        return 1
    fi

    # Handle fetch failure
    if [ "$fetch_success" = false ]; then
        # Try cached version as fallback
        if install_from_cache "$skill_name"; then
            print_warning "Using cached version of $skill_name"
            return 0
        fi

        # Prompt user for action
        while true; do
            prompt_user_action "$skill_name"
            action_result=$?

            case $action_result in
                0)  # Retry
                    if [ "$skill_type" = "github" ]; then
                        fetch_from_github "$source" "$skill_name" && install_from_cache "$skill_name" && break
                    else
                        local temp_file="$CACHE_DIR/$skill_name.tmp"
                        fetch_from_url "$source" "$temp_file" && {
                            mkdir -p "$SKILLS_DIR/$skill_name"
                            mv "$temp_file" "$SKILLS_DIR/$skill_name/SKILL.md"
                            break
                        }
                    fi
                    ;;
                2)  # Local path success
                    break
                    ;;
                3)  # Skip
                    return 0
                    ;;
                *)  # Error
                    continue
                    ;;
            esac
        done
    fi

    print_success "Skill setup complete: $skill_name"
    return 0
}

# Usage information
if [ $# -lt 3 ]; then
    echo "Usage: $0 <type> <source> <skill-name>"
    echo ""
    echo "Types:"
    echo "  github  - Clone from GitHub repository"
    echo "  url     - Download from URL"
    echo ""
    echo "Examples:"
    echo "  $0 github https://github.com/user/skill-repo.git my-skill"
    echo "  $0 url https://example.com/skill.md my-skill"
    echo ""
    echo "Features:"
    echo "  - Automatic retry on network failure (3 attempts)"
    echo "  - Fallback to cached version if available"
    echo "  - Interactive prompts for manual intervention"
    echo "  - Option to provide local path as fallback"
    echo ""
    exit 1
fi

# Run the fetch
fetch_skill "$1" "$2" "$3"
