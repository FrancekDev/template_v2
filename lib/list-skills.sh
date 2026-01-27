#!/usr/bin/env bash

# list-skills.sh - List all available skills in the template
# Usage: ./lib/list-skills.sh [category]
# Examples:
#   ./lib/list-skills.sh           # List all skills
#   ./lib/list-skills.sh workflow  # List only workflow skills

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
SKILLS_DIR="$PROJECT_ROOT/skills"

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Function to print colored output
print_color() {
    local color=$1
    shift
    echo -e "${color}$*${NC}"
}

# Function to extract metadata from SKILL.md
extract_skill_metadata() {
    local skill_dir=$1
    local skill_name=$(basename "$skill_dir")
    local skill_file="$skill_dir/SKILL.md"

    if [[ ! -f "$skill_file" ]]; then
        echo "ERROR: SKILL.md not found in $skill_dir" >&2
        return 1
    fi

    # Extract first heading as title
    local title=$(grep -m 1 "^# " "$skill_file" | sed 's/^# //' || echo "$skill_name")

    # Extract first paragraph as description (skip heading lines, get first non-empty line)
    local description=$(awk '/^[^#]/ && NF {print; exit}' "$skill_file" || echo "No description available")

    # Try to extract category from README.md or infer from common patterns
    local category="General"
    case "$skill_name" in
        interview|prd|architecture|edge-cases|story-quality)
            category="Workflow"
            ;;
        react-best-practices|agent-browser|compound-engineering)
            category="Engineering"
            ;;
        claudeception)
            category="Meta"
            ;;
    esac

    echo "$skill_name|$title|$category|$description"
}

# Function to list all skills
list_all_skills() {
    local filter_category=${1:-}

    print_color "$CYAN" "═══════════════════════════════════════════════════════════════"
    print_color "$CYAN" "  Available Skills"
    print_color "$CYAN" "═══════════════════════════════════════════════════════════════"
    echo

    local skill_count=0
    local category_counts=()

    # Collect and sort skills
    local skills=()
    for skill_dir in "$SKILLS_DIR"/*; do
        if [[ -d "$skill_dir" ]]; then
            local metadata=$(extract_skill_metadata "$skill_dir")
            if [[ -n "$metadata" ]]; then
                skills+=("$metadata")
            fi
        fi
    done

    # Sort by category, then by name
    IFS=$'\n' sorted=($(sort -t'|' -k3,3 -k1,1 <<<"${skills[*]}"))
    unset IFS

    local current_category=""
    for skill_data in "${sorted[@]}"; do
        IFS='|' read -r name title category description <<< "$skill_data"

        # Filter by category if specified
        if [[ -n "$filter_category" && "$category" != "$filter_category" ]]; then
            continue
        fi

        # Print category header if changed
        if [[ "$category" != "$current_category" ]]; then
            if [[ -n "$current_category" ]]; then
                echo
            fi
            print_color "$YELLOW" "▸ $category Skills"
            echo "───────────────────────────────────────────────────────────────"
            current_category="$category"
        fi

        # Print skill info
        print_color "$GREEN" "  [$name]"
        echo "  Title: $title"
        echo "  Description: $description"
        echo "  Location: skills/$name/SKILL.md"
        echo

        ((skill_count++))
    done

    print_color "$CYAN" "───────────────────────────────────────────────────────────────"
    print_color "$BLUE" "Total skills: $skill_count"
    echo
    print_color "$NC" "Usage:"
    print_color "$NC" "  View skill details: cat skills/<skill-name>/SKILL.md"
    print_color "$NC" "  Filter by category: $0 <category>"
    print_color "$NC" "  Categories: Workflow, Engineering, Meta"
}

# Function to show usage
show_usage() {
    cat << EOF
Usage: $0 [category]

List all available skills in the template, optionally filtered by category.

Categories:
  Workflow     - Skills that guide project lifecycle phases
  Engineering  - Domain-specific technical knowledge
  Meta         - Skills that improve the system itself

Examples:
  $0              # List all skills
  $0 Workflow     # List only workflow skills
  $0 Engineering  # List only engineering skills
  $0 Meta         # List only meta skills

Options:
  -h, --help     Show this help message

See skills/README.md for comprehensive skill documentation.
EOF
}

# Main script logic
main() {
    local filter_category=""

    # Parse arguments
    while [[ $# -gt 0 ]]; do
        case $1 in
            -h|--help)
                show_usage
                exit 0
                ;;
            Workflow|Engineering|Meta)
                filter_category=$1
                shift
                ;;
            *)
                print_color "$RED" "Error: Unknown argument '$1'"
                echo
                show_usage
                exit 1
                ;;
        esac
    done

    # Check if skills directory exists
    if [[ ! -d "$SKILLS_DIR" ]]; then
        print_color "$RED" "Error: Skills directory not found at $SKILLS_DIR"
        exit 1
    fi

    # List skills
    list_all_skills "$filter_category"
}

# Run main function
main "$@"
