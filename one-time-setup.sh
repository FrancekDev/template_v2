#!/bin/bash

# One-Time Setup Script
# Initializes the project for the Claude build workflow

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Source dependency checking library
if [ -f "$SCRIPT_DIR/lib/check-dependencies.sh" ]; then
    source "$SCRIPT_DIR/lib/check-dependencies.sh"
else
    echo "❌ Error: Dependency checking library not found"
    echo "   Expected: $SCRIPT_DIR/lib/check-dependencies.sh"
    exit 1
fi

# Color codes (from lib, but keeping for legacy)
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

print_header() {
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo -e "${BLUE}$1${NC}"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
}

print_header "Claude Build Workflow - One-Time Setup"

echo "This script will initialize your project for the Claude build workflow."
echo ""

# Check core dependencies unless skipping
if ! should_skip_checks; then
    if ! check_all_core_dependencies; then
        echo ""
        echo "❌ Setup cannot continue with missing dependencies."
        echo ""
        echo "Options:"
        echo "  1. Install the missing dependencies listed above"
        echo "  2. Skip dependency checks (not recommended): SKIP_DEPENDENCY_CHECK=1 ./one-time-setup.sh"
        echo ""
        exit 1
    fi
else
    echo "⚠️  Warning: Dependency checks skipped. Setup may fail if dependencies are missing."
    echo ""
fi

# Initialize git repository if not already initialized
if ! git rev-parse --git-dir > /dev/null 2>&1; then
    echo "Initializing git repository..."
    git init
    print_success "Git repository initialized"
else
    print_success "Git repository already initialized"
fi

# Create .gitignore if it doesn't exist
if [ ! -f "$SCRIPT_DIR/.gitignore" ]; then
    echo "Creating .gitignore..."
    cat > "$SCRIPT_DIR/.gitignore" <<'EOF'
# Workflow state
.workflow-state

# Node modules (if using Node.js)
node_modules/
npm-debug.log
yarn-error.log

# Environment variables
.env
.env.local

# Build outputs
dist/
build/
.next/
out/

# IDE
.vscode/
.idea/
*.swp
*.swo

# OS
.DS_Store
Thumbs.db

# Temporary files
*.tmp
*.bak
~*
EOF
    print_success ".gitignore created"
else
    print_success ".gitignore already exists"
fi

# Ensure directory structure exists
echo ""
echo "Checking directory structure..."

for dir in skills skills/interview skills/prd skills/architecture skills/edge-cases skills/story-quality phases tasks; do
    if [ ! -d "$SCRIPT_DIR/$dir" ]; then
        mkdir -p "$SCRIPT_DIR/$dir"
        print_success "Created directory: $dir"
    else
        print_success "Directory exists: $dir"
    fi
done

# Check for required skill files
echo ""
echo "Checking skill files..."

SKILL_FILES=(
    "skills/interview/SKILL.md"
    "skills/prd/SKILL.md"
    "skills/architecture/SKILL.md"
    "skills/edge-cases/SKILL.md"
    "skills/story-quality/SKILL.md"
)

for file in "${SKILL_FILES[@]}"; do
    if [ -f "$SCRIPT_DIR/$file" ]; then
        print_success "Skill file exists: $file"
    else
        print_warning "Skill file missing: $file"
    fi
done

# Check for phase scripts
echo ""
echo "Checking phase scripts..."

for i in {1..6}; do
    script=$(ls "$SCRIPT_DIR/phases/$i-"*.sh 2>/dev/null | head -1)
    if [ -f "$script" ]; then
        chmod +x "$script"
        print_success "Phase $i script ready: $(basename $script)"
    else
        print_warning "Phase $i script missing"
    fi
done

# Check for workflow.sh
if [ -f "$SCRIPT_DIR/workflow.sh" ]; then
    chmod +x "$SCRIPT_DIR/workflow.sh"
    print_success "Main workflow script ready"
else
    print_warning "Main workflow script missing: workflow.sh"
fi

# Check for ralph-loop.sh
if [ -f "$SCRIPT_DIR/ralph-loop.sh" ]; then
    chmod +x "$SCRIPT_DIR/ralph-loop.sh"
    print_success "Ralph loop script ready"
else
    print_warning "Ralph loop script missing: ralph-loop.sh"
fi

# Initialize workflow state
if [ ! -f "$SCRIPT_DIR/.workflow-state" ]; then
    echo "1" > "$SCRIPT_DIR/.workflow-state"
    print_success "Workflow state initialized (starting at Phase 1)"
else
    current_phase=$(cat "$SCRIPT_DIR/.workflow-state")
    print_success "Workflow state exists (currently at Phase $current_phase)"
fi

# Create initial progress.txt if it doesn't exist
if [ ! -f "$SCRIPT_DIR/progress.txt" ]; then
    cat > "$SCRIPT_DIR/progress.txt" <<'EOF'
# Codebase Patterns

This file tracks patterns and learnings from autonomous build iterations.

## Architecture
- To be discovered during implementation

## Common Patterns
- To be discovered during implementation

## Testing Strategy
- To be discovered during implementation

## Gotchas & Solutions
- To be discovered during implementation

---

# Build History

Build iterations will be logged below.

EOF
    print_success "progress.txt initialized"
else
    print_success "progress.txt already exists"
fi

# Check for CLAUDE.md
if [ -f "$SCRIPT_DIR/CLAUDE.md" ]; then
    print_success "CLAUDE.md exists (agent instructions)"
else
    print_warning "CLAUDE.md missing (Ralph loop won't work without it)"
fi

# Final summary
print_header "Setup Complete!"

echo "Your project is ready for the Claude build workflow."
echo ""
echo "Next steps:"
echo "  1. Run: ./workflow.sh"
echo "  2. Follow the interactive workflow through all phases"
echo "  3. Phase 6 will launch the autonomous build loop"
echo ""
echo "Quick reference:"
echo "  ./workflow.sh           - Main workflow orchestrator"
echo "  ./ralph-loop.sh         - Direct access to autonomous build loop"
echo "  ./phases/1-discover.sh  - Run individual phases manually"
echo ""
echo "Documentation:"
echo "  README.md     - General overview"
echo "  WORKFLOW.md   - Detailed workflow guide (create this next)"
echo "  CLAUDE.md     - Instructions for autonomous building agent"
echo ""

echo ""
print_success "Setup complete! Run ./workflow.sh to begin."
echo ""
