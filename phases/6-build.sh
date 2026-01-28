#!/bin/bash

# Phase 6: Build
# Converts PRD to prd.json and launches the Ralph autonomous build loop

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# Source dependency checking library
if [ -f "$PROJECT_ROOT/lib/check-dependencies.sh" ]; then
    source "$PROJECT_ROOT/lib/check-dependencies.sh"
fi

INPUT_FILE="$PROJECT_ROOT/tasks/prd.md"
OUTPUT_FILE="$PROJECT_ROOT/prd.json"
RALPH_SCRIPT="$PROJECT_ROOT/ralph-loop.sh"

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Phase 6: Build"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Check dependencies
if [ "$(type -t check_jq)" = "function" ] && ! should_skip_checks; then
    echo "Checking dependencies..."
    echo ""
    check_git
    check_jq true
    check_claude
    echo ""

    if [ ${#MISSING_DEPS[@]} -gt 0 ]; then
        echo "❌ Missing required dependencies. Please install them and try again."
        echo "   To skip: SKIP_DEPENDENCY_CHECK=1 ./phases/6-build.sh"
        echo ""
        exit 1
    fi
fi

# Check prerequisites
if [ ! -f "$INPUT_FILE" ]; then
    echo "❌ Error: PRD not found at $INPUT_FILE"
    echo ""
    echo "REQUIRED PREREQUISITE:"
    echo "  Complete Phases 1-5 first"
    echo ""
    echo "The workflow phases are:"
    echo "  1. ./phases/1-discover.sh      - Discovery interview"
    echo "  2. ./phases/2-generate-prd.sh  - Generate PRD"
    echo "  3. ./phases/3-architecture.sh  - Architecture planning"
    echo "  4. ./phases/4-edge-cases.sh    - Edge case analysis"
    echo "  5. ./phases/5-validate.sh      - Story quality validation"
    echo ""
    exit 1
fi

if [ ! -f "$RALPH_SCRIPT" ]; then
    echo "❌ Error: Ralph loop script not found at $RALPH_SCRIPT"
    exit 1
fi

echo "This phase will:"
echo "  1. Convert tasks/prd.md to prd.json"
echo "  2. Validate the JSON structure"
echo "  3. Launch the Ralph autonomous build loop"
echo ""
echo "The Ralph loop will:"
echo "  • Pick the highest priority incomplete story"
echo "  • Implement it (code, docs, analysis, or content)"
echo "  • Run quality checks appropriate to your tech stack"
echo "  • Commit the changes"
echo "  • Repeat until all stories are complete"
echo ""
echo "Works for code (features) and non-code (deliverables) projects."
echo ""

# Check if prd.json already exists
if [ -f "$OUTPUT_FILE" ]; then
    echo "⚠️  Warning: prd.json already exists"
    echo ""
    read -p "Do you want to overwrite? (y/n): " -r
    echo ""
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Using existing prd.json"
        echo ""
    else
        rm -f "$OUTPUT_FILE"
    fi
fi

# If prd.json doesn't exist, we need to convert from markdown
if [ ! -f "$OUTPUT_FILE" ]; then
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "Converting PRD to JSON format"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    echo "This requires Claude Code to parse the markdown PRD and convert it"
    echo "to the prd.json format required by Ralph loop."
    echo ""
    echo "The prd.json format:"
    echo "{"
    echo "  \"project\": \"Project Name\","
    echo "  \"qualityChecks\": [\"npm run typecheck\", \"npm run lint\", \"npm test\"],"
    echo "  \"userStories\": ["
    echo "    {"
    echo "      \"id\": \"US-001\","
    echo "      \"title\": \"Story Title\","
    echo "      \"description\": \"Story description\","
    echo "      \"priority\": \"high\","
    echo "      \"passes\": false,"
    echo "      \"acceptanceCriteria\": [\"criterion 1\", \"criterion 2\"]"
    echo "    }"
    echo "  ]"
    echo "}"
    echo ""

    read -p "Press Enter to get conversion instructions..."
    echo ""

    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "PRD TO JSON CONVERSION"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    echo "Run Claude Code and say:"
    echo ""
    echo "  \"Please convert tasks/prd.md to prd.json format. Extract all user"
    echo "  stories with their IDs, titles, priorities, acceptance criteria,"
    echo "  and set passes: false for all. Save to prd.json\""
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""

    read -p "Press Enter when prd.json has been created..."
    echo ""

    # Verify prd.json exists and is valid
    if [ ! -f "$OUTPUT_FILE" ]; then
        echo "❌ Error: prd.json not found at $OUTPUT_FILE"
        echo "   Please create it and run this script again"
        exit 1
    fi
fi

# Validate JSON
echo "Validating prd.json..."
if jq empty "$OUTPUT_FILE" 2>/dev/null; then
    echo "✓ prd.json is valid JSON"
else
    echo "❌ Error: prd.json is not valid JSON"
    echo "   Please fix the JSON syntax and run this script again"
    exit 1
fi

# Offer to update quality checks based on tech stack
echo ""
if [ -f "$PROJECT_ROOT/.template-config" ]; then
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "Quality Check Configuration"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    echo "Would you like to update quality checks based on your tech stack?"
    echo "This will set appropriate checks (typecheck, lint, test) for your"
    echo "selected technology."
    echo ""
    read -p "Update quality checks? (y/n): " -r
    echo ""
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        "$PROJECT_ROOT/lib/update-quality-checks.sh"
    else
        echo "Skipping quality check update."
        echo "You can run ./lib/update-quality-checks.sh manually later."
    fi
    echo ""
else
    echo ""
    echo "⚠️  No tech stack configured (.template-config not found)"
    echo "   Quality checks will use default values from prd.json"
    echo "   Run ./workflow.sh to configure your tech stack"
    echo ""
fi

# Show summary
TOTAL_STORIES=$(jq '.userStories | length' "$OUTPUT_FILE")
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "PRD Summary"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
jq -r '"
Project: \(.project)
Total Stories: \(.userStories | length)
Quality Checks: \(.qualityChecks | join(", "))
"' "$OUTPUT_FILE"

echo ""
echo "User Stories:"
jq -r '.userStories[] | "  [\(.id)] \(.title) (Priority: \(.priority))"' "$OUTPUT_FILE"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Ask to start Ralph loop
echo "Ready to start the autonomous build loop!"
echo ""
echo "The Ralph loop will work through all $TOTAL_STORIES stories autonomously."
echo "Each iteration will:"
echo "  1. Pick the next story"
echo "  2. Implement it"
echo "  3. Run quality checks"
echo "  4. Commit if checks pass"
echo "  5. Update progress.txt"
echo ""

read -p "Start Ralph loop now? (y/n): " -r
echo ""

if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "Starting Ralph loop..."
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""

    # Make Ralph script executable
    chmod +x "$RALPH_SCRIPT"

    # Launch Ralph loop
    exec "$RALPH_SCRIPT"
else
    echo "Skipping Ralph loop start."
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "✓ Phase 6: Build - Ready"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    echo "Your prd.json is configured and validated."
    echo "The autonomous build system is ready to implement all $TOTAL_STORIES stories."
    echo ""
    echo "NEXT STEPS:"
    echo "  To start the autonomous build:"
    echo "    ./ralph-loop.sh"
    echo ""
    echo "  To monitor progress during the build:"
    echo "    tail -f progress.txt"
    echo ""
    echo "  The loop will run until all stories are complete or an error occurs."
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
fi
