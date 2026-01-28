# Token Efficiency Guide

This guide explains how the template optimizes for minimal token usage while maintaining functionality.

## Why Token Efficiency Matters

- **Cost**: Claude API charges per token input/output
- **Speed**: Fewer tokens = faster responses
- **Context**: Fits more relevant context within limits

## Built-in Optimizations

### 1. Concise Prompts

**Ralph Loop**: Uses CLAUDE.md directly without redundant iteration preambles.

**Before** (verbose):
```bash
# Iteration X for Story US-XXX - FRESH CONTEXT

**IMPORTANT:** You are starting a NEW iteration with COMPLETELY FRESH CONTEXT.
You do NOT remember anything from previous iterations in this loop.

Your ONLY memory comes from:
- **Git commits** - Previous story implementations
- **progress.txt** - Learnings and patterns discovered
- **prd.json** - Task completion status

[Then includes full CLAUDE.md content...]
```

**After** (efficient):
```bash
# Uses CLAUDE.md directly - no redundant preamble
# All context instructions already in CLAUDE.md
```

**Savings**: ~150 tokens per iteration × N iterations = significant savings

### 2. Progress File Management

**Size Monitoring**: Automatic checks warn when progress.txt exceeds thresholds:
- **Warning**: 1MB - suggests consolidation
- **Error**: 5MB - blocks execution until consolidated

**Check command**:
```bash
./lib/check-progress-size.sh
```

**Consolidation workflow**:
```bash
# Review learnings and mark as approved/rejected
./lib/review-learnings.sh

# Apply approved learnings to SKILL.md or AGENTS.md files
./lib/apply-learnings.sh

# Full consolidation - archives old entries
./lib/consolidate-progress.sh
```

**Strategy**:
1. Recent entries (last 20 or last 30 days) stay in progress.txt
2. Approved patterns move to SKILL.md or AGENTS.md files
3. Old entries archive to progress-archive.txt
4. Prevents unbounded growth

### 3. Skill Documentation

Skills are comprehensive but focused:
- **Necessary examples**: Show patterns, not every permutation
- **Cross-references**: Link to other docs rather than duplicate
- **Structured format**: Easy to scan, skip irrelevant sections

**Good practices**:
- ✓ Show one clear example per concept
- ✓ Use tables for option comparisons
- ✓ Keep examples minimal but complete
- ✗ Avoid explaining obvious concepts
- ✗ Don't duplicate content across skills

### 4. Phase Scripts

Phase scripts are interactive (user-driven), so verbosity is acceptable:
- Clear instructions help user understand workflow
- Only loaded once per phase, not in loops

**Not optimized** (intentionally):
- Phase scripts display verbose prompts
- User-facing messages prioritize clarity over brevity

## Tips for Template Users

### When Working with Claude Code

**1. Be specific in requests**
```bash
# Good: Direct and clear
"Implement US-013 token efficiency optimizations"

# Bad: Vague, requires clarification loop
"Make things better"
```

**2. Reference existing context**
```bash
# Good: Leverages git history
"Following the pattern in US-012, implement skill registry"

# Bad: Asks Claude to recreate known context
"Explain the entire skill system architecture then implement registry"
```

**3. Use git history as memory**
```bash
# Good: Let git store implementation details
git log --oneline
git show <commit-hash>

# Bad: Ask Claude to remember implementation details across sessions
```

### When Customizing the Template

**1. Keep CLAUDE.md concise**
- Focus on workflow, not explanations
- Assume Claude knows common patterns
- Use bullets and short sentences

**2. Consolidate progress.txt regularly**
```bash
# After completing 5-10 stories
./lib/review-learnings.sh
./lib/apply-learnings.sh
```

**3. Limit skill file size**
- Target: < 500 lines per SKILL.md
- If larger, split into multiple focused skills
- Extract reference material to separate docs

**4. Use AGENTS.md strategically**
- Put directory-specific patterns in AGENTS.md
- Keep it under 200 lines
- Archive old patterns after major refactors

## Measuring Token Usage

### Check file sizes
```bash
# Show all documentation sizes
wc -l CLAUDE.md progress.txt skills/*/SKILL.md */AGENTS.md

# Check progress.txt size in MB
ls -lh progress.txt
```

### Estimate tokens
Rough approximation: **4 characters ≈ 1 token**

```bash
# Count characters in context files
wc -c CLAUDE.md progress.txt
```

### Monitor API usage
Claude Code shows token usage in responses:
```
Token usage: 45448/200000; 154552 remaining
```

## Advanced: Custom Quality Checks

Add token efficiency checks to your prd.json:

```json
{
  "qualityChecks": [
    "bash -c '[ $(wc -c < progress.txt) -lt 1048576 ] || (echo \"progress.txt exceeds 1MB\"; exit 1)'",
    "bash -c '[ $(wc -l < CLAUDE.md) -lt 500 ] || (echo \"CLAUDE.md too long\"; exit 1)'"
  ]
}
```

## Implementation Details (US-013)

This guide documents optimizations implemented in US-013:

1. **Ralph loop optimization**: Removed redundant iteration preambles
2. **Progress monitoring**: Added lib/check-progress-size.sh
3. **Consolidation hooks**: Integrated size checks into ralph-loop.sh
4. **Documentation**: Created this guide

### Files Modified
- `ralph-loop.sh` - Removed verbose iteration prompts (~150 tokens/iteration)
- `lib/check-progress-size.sh` - New progress.txt size monitoring
- `lib/consolidate-progress.sh` - Placeholder for US-016 implementation
- `docs/TOKEN-EFFICIENCY.md` - This guide

### Acceptance Criteria Fulfilled
- ✓ Workflow phases use concise prompts
- ✓ Skills avoid unnecessary context loading
- ✓ Progress.txt consolidation prevents unbounded growth
- ✓ Documentation includes tips for reducing token usage
- ✓ Autonomous build loop chunks work efficiently

## Progress Consolidation (US-016)

Full progress.txt consolidation is now available via `./lib/consolidate-progress.sh`:

**Features**:
- Automatically archives entries older than 30 days
- Alternatively archives [APPLIED] learnings
- Keeps last 20 entries regardless of age
- Preserves Codebase Patterns section
- Creates backups before modification
- Logs all changes

**Two consolidation modes**:

1. **Applied learnings mode** (recommended after running apply-learnings.sh):
   - Archives entries marked with [APPLIED] tag
   - Keeps [APPROVED] and unapplied entries active
   - Best for regular maintenance after applying learnings

2. **Date-based mode** (for long-running projects):
   - Archives entries older than 30 days
   - Always keeps last 20 entries
   - Best for initial cleanup of old projects

**Usage**:
```bash
# Interactive consolidation
./lib/consolidate-progress.sh

# The script will prompt you to:
# 1. Choose consolidation mode (if no [APPLIED] learnings exist)
# 2. Confirm before making changes
# 3. Review before/after stats
```

**When to consolidate**:
- When progress.txt exceeds 1MB (warning threshold)
- After applying multiple learnings via apply-learnings.sh
- Periodically (every 10-15 stories completed)
- Before starting a new major project phase

**Output**:
- `progress.txt` - Reduced to recent/active entries
- `progress-archive.txt` - Archived old entries
- `.backups/` - Timestamped backups
- `logs/consolidate-progress.log` - Change log
