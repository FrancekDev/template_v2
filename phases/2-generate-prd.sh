#!/bin/bash

# Phase 2: Generate PRD
# Transforms discovery interview notes into a comprehensive Product Requirements Document

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# Source dependency checking library
if [ -f "$PROJECT_ROOT/lib/check-dependencies.sh" ]; then
    source "$PROJECT_ROOT/lib/check-dependencies.sh"
fi

SKILL_FILE="$PROJECT_ROOT/skills/prd/SKILL.md"
INPUT_FILE="$PROJECT_ROOT/tasks/interview-notes.md"
OUTPUT_FILE="$PROJECT_ROOT/tasks/prd.md"

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Phase 2: Generate PRD"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Check dependencies
if [ "$(type -t check_claude)" = "function" ] && ! should_skip_checks; then
    echo "Checking dependencies..."
    echo ""
    check_claude
    echo ""

    if [ ${#MISSING_DEPS[@]} -gt 0 ]; then
        echo "❌ Missing required dependencies. Please install them and try again."
        echo "   To skip: SKIP_DEPENDENCY_CHECK=1 ./phases/2-generate-prd.sh"
        echo ""
        exit 1
    fi
fi

# Check prerequisites
if [ ! -f "$SKILL_FILE" ]; then
    echo "❌ Error: Skill file not found at $SKILL_FILE"
    exit 1
fi

if [ ! -f "$INPUT_FILE" ]; then
    echo "❌ Error: Interview notes not found at $INPUT_FILE"
    echo ""
    echo "REQUIRED PREREQUISITE:"
    echo "  Complete Phase 1 first by running: ./phases/1-discover.sh"
    echo ""
    echo "Phase 1 will conduct a discovery interview and generate interview notes."
    echo ""
    exit 1
fi

# Check if output already exists
if [ -f "$OUTPUT_FILE" ]; then
    echo "⚠️  Warning: PRD already exists at $OUTPUT_FILE"
    echo ""
    read -p "Do you want to overwrite? (y/n): " -r
    echo ""
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Skipping PRD generation. Using existing PRD."
        exit 0
    fi
fi

echo "This phase will transform your discovery interview notes into a"
echo "comprehensive Product Requirements Document (PRD) with well-defined"
echo "user stories."
echo ""
echo "Works for both code and non-code projects:"
echo "  • Code: Features, components, APIs"
echo "  • Docs: Sections, guides, references"
echo "  • Research: Analyses, visualizations, reports"
echo ""
echo "The process:"
echo "  1. Review interview notes"
echo "  2. Ask 3-5 clarifying questions"
echo "  3. Generate PRD with user stories"
echo "  4. Iterate based on your feedback"
echo ""

read -p "Press Enter to start PRD generation..."
echo ""

# Create combined prompt
TEMP_PROMPT="/tmp/prd-prompt-$$.md"

cat > "$TEMP_PROMPT" <<EOF
# Generate PRD from Discovery Interview

You are generating a Product Requirements Document (PRD) from discovery interview notes.

## Instructions

1. Read the interview notes below
2. Follow the PRD generation process in the skill file
3. Ask 3-5 clarifying questions before generating the PRD
4. Generate a comprehensive PRD with well-defined user stories
5. Tell the user to save the output to tasks/prd.md

---

## Discovery Interview Notes

$(cat "$INPUT_FILE")

---

## PRD Generation Skill

$(cat "$SKILL_FILE")

EOF

echo "Starting PRD generation with Claude Code..."
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "Option 1 - Run Claude Code in this terminal:"
echo "  claude code"
echo ""
echo "  Then say: \"Please generate a PRD from my interview notes in"
echo "  tasks/interview-notes.md following skills/prd/SKILL.md\""
echo ""
echo "Option 2 - Use the combined prompt:"
echo "  cat $TEMP_PROMPT | claude code"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Offer to display the full prompt
read -p "Would you like me to display the full PRD generation prompt? (y/n): " -r
echo ""

if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "PRD GENERATION PROMPT"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    cat "$TEMP_PROMPT"
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    echo "Copy the above prompt and use it with Claude Code."
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✓ Phase 2: Generate PRD - Ready"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "NEXT STEPS:"
echo "  1. Generate PRD with Claude Code (see instructions above)"
echo "  2. Answer clarifying questions during generation"
echo "  3. Review the generated PRD for completeness"
echo "  4. Iterate if needed until satisfied"
echo "  5. Save the final PRD to: $OUTPUT_FILE"
echo ""
echo "When ready to proceed:"
echo "  ./phases/3-architecture.sh"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Clean up
rm -f "$TEMP_PROMPT"
