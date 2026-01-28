#!/bin/bash

# Phase 1: Discovery Interview
# Conducts interactive discovery interview to gather product requirements

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
SKILL_FILE="$PROJECT_ROOT/skills/interview/SKILL.md"
OUTPUT_FILE="$PROJECT_ROOT/tasks/interview-notes.md"

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Phase 1: Discovery Interview"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Check if skill file exists
if [ ! -f "$SKILL_FILE" ]; then
    echo "❌ Error: Skill file not found at $SKILL_FILE"
    echo ""
    echo "REQUIRED PREREQUISITE:"
    echo "  Run ./one-time-setup.sh to initialize the template"
    echo ""
    echo "This will create all required skill files and directory structure."
    echo ""
    exit 1
fi

# Check if output already exists
if [ -f "$OUTPUT_FILE" ]; then
    echo "⚠️  Warning: Interview notes already exist at $OUTPUT_FILE"
    echo ""
    read -p "Do you want to overwrite? (y/n): " -r
    echo ""
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Skipping discovery phase. Using existing interview notes."
        exit 0
    fi
fi

echo "This phase will conduct an interactive discovery interview to understand"
echo "what product you want to build."
echo ""
echo "I'll ask questions across 5 key areas:"
echo "  1. Problem & Solution"
echo "  2. Target Users"
echo "  3. Core Features"
echo "  4. Success Metrics"
echo "  5. Scope & Boundaries"
echo ""
echo "The conversation will be interactive - I'll ask follow-up questions"
echo "to dig deeper and clarify your vision."
echo ""

read -p "Press Enter to start the discovery interview..."
echo ""

# Create a combined prompt file
TEMP_PROMPT="/tmp/discovery-prompt-$$.md"

cat > "$TEMP_PROMPT" <<'EOF'
# Discovery Interview

You are about to conduct a discovery interview following the instructions in the skill file below.

**Important Instructions:**
1. Follow the discovery interview process exactly as described
2. Ask questions one at a time, wait for user responses
3. Ask follow-up questions to clarify vague responses
4. After completing all questions, generate the formatted summary
5. At the end, tell the user to save the summary to tasks/interview-notes.md

---

EOF

cat "$SKILL_FILE" >> "$TEMP_PROMPT"

echo "Starting Claude Code with discovery interview skill..."
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Note: The user needs to run claude command manually or copy the prompt
# This is because we can't directly pipe into an interactive Claude session

echo "Option 1 - Run Claude Code directly:"
echo "  claude code"
echo ""
echo "  Then paste this prompt:"
echo "  \"Please follow the discovery interview process in skills/interview/SKILL.md\""
echo ""
echo "Option 2 - Use the prompt file:"
echo "  claude code < $TEMP_PROMPT"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "After completing the interview:"
echo "1. Claude will generate formatted interview notes"
echo "2. Save the output to: $OUTPUT_FILE"
echo "3. Run: ./phases/2-generate-prd.sh"
echo ""

# Offer to open Claude with the skill
read -p "Would you like me to display the discovery interview prompt? (y/n): " -r
echo ""

if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "DISCOVERY INTERVIEW PROMPT"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    cat "$TEMP_PROMPT"
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    echo "Copy the above prompt and use it with Claude Code."
    echo "Then save the interview notes to: $OUTPUT_FILE"
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✓ Phase 1: Discovery Interview - Ready"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "NEXT STEPS:"
echo "  1. Complete the discovery interview with Claude Code"
echo "  2. Save the interview notes to: $OUTPUT_FILE"
echo "  3. Review the notes to ensure all key areas are covered"
echo ""
echo "When ready to proceed:"
echo "  ./phases/2-generate-prd.sh"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Clean up temp file
rm -f "$TEMP_PROMPT"
