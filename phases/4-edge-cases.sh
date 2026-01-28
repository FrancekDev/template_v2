#!/bin/bash

# Phase 4: Edge Case Analysis
# Systematically identifies edge cases and updates the PRD

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
SKILL_FILE="$PROJECT_ROOT/skills/edge-cases/SKILL.md"
INPUT_FILE="$PROJECT_ROOT/tasks/prd.md"
BACKUP_FILE="$PROJECT_ROOT/tasks/prd-before-edge-cases.md"

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Phase 4: Edge Case Analysis"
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

echo "This phase will analyze your PRD for edge cases across 7 categories:"
echo ""
echo "  1. Authentication & Authorization"
echo "  2. Data Validation & Input"
echo "  3. Network & API Errors"
echo "  4. State & Race Conditions"
echo "  5. Empty States & No Data"
echo "  6. Boundary Conditions & Limits"
echo "  7. Third-Party & External Dependencies"
echo ""
echo "The PRD will be updated with additional stories and acceptance criteria."
echo ""

# Create backup
if [ ! -f "$BACKUP_FILE" ]; then
    echo "Creating backup of PRD before edge case analysis..."
    cp "$INPUT_FILE" "$BACKUP_FILE"
    echo "✓ Backup saved to: $BACKUP_FILE"
    echo ""
fi

read -p "Press Enter to start edge case analysis..."
echo ""

# Create combined prompt
TEMP_PROMPT="/tmp/edge-cases-prompt-$$.md"

cat > "$TEMP_PROMPT" <<EOF
# Analyze PRD for Edge Cases

You are performing a comprehensive edge case analysis on the PRD.

## Instructions

1. Read the PRD below
2. Follow the edge case analysis process in the skill file
3. Systematically analyze each user story across all 7 categories
4. Update the PRD with new stories or acceptance criteria
5. Generate a summary report of findings
6. Tell the user to save the updated PRD back to tasks/prd.md

**Important:** This will modify the existing PRD. A backup has been created at tasks/prd-before-edge-cases.md

---

## Product Requirements Document

$(cat "$INPUT_FILE")

---

## Edge Case Analysis Skill

$(cat "$SKILL_FILE")

EOF

echo "Starting edge case analysis with Claude Code..."
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "To run this phase:"
echo ""
echo "  claude code"
echo ""
echo "  Then say: \"Please analyze tasks/prd.md for edge cases following"
echo "  skills/edge-cases/SKILL.md and update the PRD\""
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Offer to display the full prompt
read -p "Would you like me to display the full edge case analysis prompt? (y/n): " -r
echo ""

if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "EDGE CASE ANALYSIS PROMPT"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    cat "$TEMP_PROMPT"
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✓ Phase 4: Edge Case Analysis - Ready"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "NEXT STEPS:"
echo "  1. Generate edge case analysis with Claude Code (see instructions above)"
echo "  2. Review the updated PRD with newly identified edge cases"
echo "  3. Review the edge case analysis summary"
echo "  4. Make any adjustments to new stories or acceptance criteria"
echo "  5. Save the updated PRD to: $INPUT_FILE"
echo ""
echo "Note: Original PRD backed up at: $BACKUP_FILE"
echo ""
echo "When ready to proceed:"
echo "  ./phases/5-validate.sh"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Clean up
rm -f "$TEMP_PROMPT"
