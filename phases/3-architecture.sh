#!/bin/bash

# Phase 3: Architecture Planning
# Designs the technical architecture for the product

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
SKILL_FILE="$PROJECT_ROOT/skills/architecture/SKILL.md"
INPUT_FILE="$PROJECT_ROOT/tasks/prd.md"
OUTPUT_FILE="$PROJECT_ROOT/tasks/architecture.md"

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Phase 3: Architecture Planning"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Check prerequisites
if [ ! -f "$SKILL_FILE" ]; then
    echo "❌ Error: Skill file not found at $SKILL_FILE"
    exit 1
fi

if [ ! -f "$INPUT_FILE" ]; then
    echo "❌ Error: PRD not found at $INPUT_FILE"
    echo ""
    echo "REQUIRED PREREQUISITE:"
    echo "  Complete Phase 2 first by running: ./phases/2-generate-prd.sh"
    echo ""
    echo "Phase 2 will generate a Product Requirements Document from your interview notes."
    echo ""
    exit 1
fi

# Check if output already exists
if [ -f "$OUTPUT_FILE" ]; then
    echo "⚠️  Warning: Architecture document already exists at $OUTPUT_FILE"
    echo ""
    read -p "Do you want to overwrite? (y/n): " -r
    echo ""
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Skipping architecture planning. Using existing architecture."
        exit 0
    fi
fi

echo "This phase will design the technical architecture for your product."
echo ""
echo "The architecture plan will include:"
echo "  • Tech stack selection (frontend, backend, database)"
echo "  • Data model and API design"
echo "  • Directory structure"
echo "  • Security and testing strategy"
echo "  • Deployment approach"
echo ""

read -p "Press Enter to start architecture planning..."
echo ""

# Create combined prompt
TEMP_PROMPT="/tmp/architecture-prompt-$$.md"

cat > "$TEMP_PROMPT" <<EOF
# Design Technical Architecture

You are designing the technical architecture for the product described in the PRD.

## Instructions

1. Read the PRD below
2. Follow the architecture planning process in the skill file
3. Propose a complete technical architecture
4. Ask for user feedback on tech stack choices
5. Tell the user to save the final architecture to tasks/architecture.md

---

## Product Requirements Document

$(cat "$INPUT_FILE")

---

## Architecture Planning Skill

$(cat "$SKILL_FILE")

EOF

echo "Starting architecture planning with Claude Code..."
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "To run this phase:"
echo ""
echo "  claude code"
echo ""
echo "  Then say: \"Please design the architecture for my product based on"
echo "  tasks/prd.md following skills/architecture/SKILL.md\""
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Offer to display the full prompt
read -p "Would you like me to display the full architecture prompt? (y/n): " -r
echo ""

if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "ARCHITECTURE PLANNING PROMPT"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    cat "$TEMP_PROMPT"
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✓ Phase 3: Architecture Planning - Ready"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "NEXT STEPS:"
echo "  1. Generate architecture plan with Claude Code (see instructions above)"
echo "  2. Review proposed tech stack and architecture decisions"
echo "  3. Provide feedback on technology choices"
echo "  4. Iterate until architecture is well-defined"
echo "  5. Save the final architecture to: $OUTPUT_FILE"
echo ""
echo "When ready to proceed:"
echo "  ./phases/4-edge-cases.sh"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Clean up
rm -f "$TEMP_PROMPT"
