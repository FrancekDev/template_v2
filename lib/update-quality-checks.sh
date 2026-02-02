#!/bin/bash

# Update Quality Checks in prd.json
# Updates the qualityChecks array in prd.json based on the selected tech stack

set -euo pipefail

# Cleanup temp files on exit
TEMP_FILE=""
cleanup() {
    rm -f "${TEMP_FILE:-}" 2>/dev/null || true
}
trap cleanup EXIT

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
CONFIG_FILE="$PROJECT_ROOT/.template-config"
PRD_FILE="$PROJECT_ROOT/prd.json"

# Source validation library
source "$SCRIPT_DIR/validate-state.sh"

# Color codes
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Get tech stack from config
get_tech_stack() {
    if [ -f "$CONFIG_FILE" ]; then
        grep "^TECH_STACK=" "$CONFIG_FILE" 2>/dev/null | cut -d'=' -f2 || echo ""
    else
        echo ""
    fi
}

# Get quality checks for tech stack
get_quality_checks() {
    local tech_stack=$1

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

# Main function
main() {
    echo -e "${BLUE}Updating Quality Checks in prd.json${NC}"
    echo ""

    # Check if config file exists
    if [ ! -f "$CONFIG_FILE" ]; then
        echo -e "${RED}Error: .template-config not found${NC}"
        echo "Run ./workflow.sh to select a tech stack first"
        exit 1
    fi

    # Validate config file
    if ! validate_template_config "$CONFIG_FILE"; then
        echo ""
        echo -e "${RED}Invalid or corrupted .template-config file${NC}"
        prompt_config_recovery "$CONFIG_FILE"
        exit 1
    fi

    # Check if prd.json exists
    if [ ! -f "$PRD_FILE" ]; then
        echo -e "${RED}Error: prd.json not found${NC}"
        echo "Run phases/6-build.sh to create prd.json first"
        exit 1
    fi

    # Check if jq is installed
    if ! command -v jq &> /dev/null; then
        echo -e "${RED}Error: jq is not installed${NC}"
        echo "Install with: brew install jq"
        exit 1
    fi

    # Get tech stack
    tech_stack=$(get_tech_stack)
    if [ -z "$tech_stack" ]; then
        echo -e "${RED}Error: Tech stack not configured${NC}"
        echo "Run ./workflow.sh to select a tech stack"
        exit 1
    fi

    echo "Tech stack: $tech_stack"
    echo ""

    # Get quality checks for this tech stack
    quality_checks=$(get_quality_checks "$tech_stack")

    echo "Quality checks for $tech_stack:"
    echo "$quality_checks" | jq -r '.[]' | while read -r check; do
        echo "  • $check"
    done
    echo ""

    # Create backup
    backup_file="$PRD_FILE.backup.$(date +%Y%m%d_%H%M%S)"
    cp "$PRD_FILE" "$backup_file"
    echo -e "${YELLOW}Backup created: $backup_file${NC}"
    echo ""

    # Update prd.json with new quality checks
    TEMP_FILE=$(mktemp)
    jq --argjson checks "$quality_checks" '.qualityChecks = $checks' "$PRD_FILE" > "$TEMP_FILE"
    mv "$TEMP_FILE" "$PRD_FILE"
    TEMP_FILE=""  # Clear after successful move

    echo -e "${GREEN}✓ Quality checks updated in prd.json${NC}"
    echo ""
    echo "To verify, run:"
    echo "  jq '.qualityChecks' prd.json"
    echo ""
}

# Run main
main
