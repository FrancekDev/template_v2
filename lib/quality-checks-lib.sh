#!/bin/bash

# Quality Checks Library
# Shared functions for quality check configuration based on tech stack

# Get tech stack from config file
# Accepts config file path as parameter, or searches common locations
get_tech_stack() {
    local config_file="${1:-}"

    # If no config file specified, search common locations
    if [ -z "$config_file" ]; then
        if [ -n "${CONFIG_FILE:-}" ] && [ -f "$CONFIG_FILE" ]; then
            config_file="$CONFIG_FILE"
        elif [ -n "${PROJECT_ROOT:-}" ] && [ -f "$PROJECT_ROOT/.template-config" ]; then
            config_file="$PROJECT_ROOT/.template-config"
        elif [ -n "${SCRIPT_DIR:-}" ] && [ -f "$SCRIPT_DIR/.template-config" ]; then
            config_file="$SCRIPT_DIR/.template-config"
        elif [ -f ".template-config" ]; then
            config_file=".template-config"
        fi
    fi

    if [ -f "$config_file" ]; then
        grep "^TECH_STACK=" "$config_file" 2>/dev/null | cut -d'=' -f2 || echo ""
    else
        echo ""
    fi
}

# Get quality checks array for a given tech stack
# Returns JSON array of quality check commands
get_quality_checks() {
    local tech_stack="${1:-$(get_tech_stack)}"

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
