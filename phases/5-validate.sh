#!/bin/bash

# Phase 5: Story Quality Validation
# Validates all user stories meet quality standards for autonomous building

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
SKILL_FILE="$PROJECT_ROOT/skills/story-quality/SKILL.md"
INPUT_FILE="$PROJECT_ROOT/tasks/prd.md"
REPORT_FILE="$PROJECT_ROOT/tasks/story-quality-report.md"

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Phase 5: Story Quality Validation"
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

echo "This phase will validate all user stories against quality criteria:"
echo ""
echo "  1. Clear and Concise (1-2 lines, single objective)"
echo "  2. Single Session Scope (completable in one iteration)"
echo "  3. Testable Acceptance Criteria (3-5 specific criteria)"
echo "  4. Clear Dependencies (no circular dependencies)"
echo "  5. Appropriate Priority (aligned with dependencies)"
echo "  6. Complexity Estimate (Simple/Medium/Complex)"
echo "  7. Technical Feasibility (implementable with tech stack)"
echo ""
echo "A validation report will be generated with specific recommendations."
echo ""

read -p "Press Enter to start story quality validation..."
echo ""

# Create combined prompt
TEMP_PROMPT="/tmp/validate-prompt-$$.md"

cat > "$TEMP_PROMPT" <<EOF
# Validate Story Quality

You are performing a comprehensive quality validation on all user stories in the PRD.

## Instructions

1. Read the PRD below
2. Follow the story quality validation process in the skill file
3. Analyze each story against all 7 quality criteria
4. Generate a detailed validation report
5. Categorize issues by severity (BLOCKING, HIGH, MEDIUM, LOW)
6. Provide specific fix recommendations
7. Tell the user to save the report to tasks/story-quality-report.md

---

## Product Requirements Document

$(cat "$INPUT_FILE")

---

## Story Quality Validation Skill

$(cat "$SKILL_FILE")

EOF

echo "Starting story quality validation with Claude Code..."
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "To run this phase:"
echo ""
echo "  claude code"
echo ""
echo "  Then say: \"Please validate the story quality in tasks/prd.md"
echo "  following skills/story-quality/SKILL.md\""
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Offer to display the full prompt
read -p "Would you like me to display the full validation prompt? (y/n): " -r
echo ""

if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "STORY QUALITY VALIDATION PROMPT"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    cat "$TEMP_PROMPT"
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✓ Phase 5: Story Quality Validation - Ready"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "NEXT STEPS:"
echo "  1. Generate validation report with Claude Code (see instructions above)"
echo "  2. Review the validation report for story quality issues"
echo "  3. Fix any BLOCKING issues in the PRD"
echo "  4. Address HIGH priority issues"
echo "  5. Save the report to: $REPORT_FILE"
echo "  6. If fixes were made, optionally re-run validation"
echo ""
echo "When ready to proceed:"
echo "  ./phases/6-build.sh"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Clean up
rm -f "$TEMP_PROMPT"
