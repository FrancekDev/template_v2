# Discovered Patterns

This document contains high-level reusable patterns extracted from building this autonomous agent template. These patterns represent battle-tested solutions from 30+ user stories and iterations.

**Note**: These are reference examples, not prescriptive rules. Adapt them to your project's needs.

---

## 1. Skill Integration Patterns

### Structure and Documentation
- **Consistent directory structure**: `skills/[skill-name]/SKILL.md`
- **Comprehensive documentation**: What/Why/When/How/Examples/Best Practices/Integration/Resources
- **SKILL.md should be 200-500 lines** for comprehensive coverage
- **Research phase is crucial**: Use WebSearch and WebFetch to find official docs, GitHub repos, examples
- **WORKFLOW.md acts as central hub**: Update file structure diagram and add dedicated skill section

### Integration Workflow
1. Research via web search and official documentation
2. Create `skills/[name]/` directory
3. Write comprehensive SKILL.md (200+ lines)
4. Update WORKFLOW.md with skill section
5. Update file structure diagram
6. Test skill loading via Skill tool
7. Document learnings in progress.txt
8. Commit changes

### Discovery and Registry
- **Skill categorization**: Workflow (lifecycle phases), Engineering (technical knowledge), Meta (system improvement)
- **Metadata extraction**: First `# heading` = title, first paragraph = description
- **Discovery scripts**: `lib/list-skills.sh` with filtering by category
- **Central registry**: `skills/README.md` with all skills documented

---

## 2. Learning Management Workflow

### Three-Stage Workflow
1. **Capture**: Record insights to progress.txt (automatic, manual, on-demand)
2. **Review**: Tag entries as `[APPROVED]` or `[REJECTED: reason]`
3. **Apply**: Move approved learnings to SKILL.md/AGENTS.md files
4. **Consolidate**: Archive old/applied entries to manage file size

### Tag Progression System
- **Untagged** → Initial learning entry
- **[APPROVED]** → Reviewed and approved for application
- **[REJECTED: reason]** → Marked as not applicable
- **[APPLIED]** → Successfully applied to documentation

### Tools and Commands
```bash
# Capture learnings (3 methods)
./lib/learning.sh capture              # Interactive capture
/claudeception                         # On-demand via skill
# Auto-captured during story completion

# Review learnings
./lib/learning.sh review               # Tag as approved/rejected/skip

# Apply to documentation
./lib/learning.sh apply                # Interactive file selection

# Consolidate old entries
./lib/learning.sh consolidate          # Archive by status or date
```

### File Suggestion Algorithm
- **Skill-specific keywords** → `skills/[name]/SKILL.md`
- **Architectural keywords** (pattern, organization) → `AGENTS.md`
- **Directory keywords** (lib/, helper) → `[dir]/AGENTS.md`
- **Default fallback** → `AGENTS.md`

---

## 3. Backup and Recovery Patterns

### Centralized Backup Utility
```bash
# Check file status
./lib/progress-backup.sh detect

# List available backups
./lib/progress-backup.sh list

# Restore from backup (1-5)
./lib/progress-backup.sh restore progress.txt 1

# Interactive recovery mode
./lib/progress-backup.sh recover
```

### Backup Strategy
- **Timestamped backups**: `filename.YYYYMMDD_HHMMSS.backup`
- **Automatic rotation**: Keep last 5 backups to prevent unlimited disk usage
- **Stored in `.backups/` directory**: Excluded from git
- **Backup before ANY modification**: Defensive programming
- **Individual backups per file**: Each modified file gets its own backup

### Validation and Recovery
- **Progressive validation**: Quick checks first (encoding), then deeper analysis (structure, format)
- **Multiple recovery paths**: Restore from backup, manual edit with validation, fresh start from template
- **Safety backups before recovery**: Create backup even when recovering corrupted file
- **Audit trail**: Log all operations to `logs/` directory

### Recovery Mode Options
1. **Restore from automatic backup** (safest, easiest)
2. **Manual editing with validation** (for experienced users)
3. **Fresh start from template** (last resort)
4. **Exit without changes** (if issue was false alarm)

---

## 4. Quality Check Patterns by Tech Stack

### Tech Stack Mapping
```javascript
// Node.js/React
["npm run typecheck", "npm run lint", "npm test"]

// Python
["python -m mypy .", "python -m pylint .", "python -m pytest"]

// Go
["go vet ./...", "go test ./..."]

// Documentation
["bash -c \"test -f README.md\"", "bash -c \"test -f docs/\""]

// Research
["bash -c \"echo 'No quality checks for research projects'\""]

// Agnostic
[] // User configures manually
```

### Quality Check Philosophy
- **Must pass ALL checks before commit**: Enforced by agent following CLAUDE.md
- **Checks should be fast**: < 2 minutes total to not slow loop
- **Checks should be deterministic**: No flaky tests
- **Configured automatically per tech stack**: Via `lib/update-quality-checks.sh`
- **Can be customized**: Edit prd.json qualityChecks array

### Script Design for prd.json Modification
- **Always create timestamped backup** before modifying
- **Use jq with --argjson**: `jq --argjson checks "$checks" '.qualityChecks = $checks'`
- **Write to temp file first, then move**: Atomic operation
- **Validate prerequisites**: config exists, prd.json exists, jq installed
- **Clear error messages**: Guide user to fix issues

---

## 5. Ralph Loop Story Selection Patterns

### Fresh Context Design
- **Kill all Claude processes between iterations**: `pkill -f "claude"`
- **Each iteration gets fresh context**: Via iteration-specific prompt
- **Agent memory comes ONLY from**: Git commits, progress.txt, prd.json
- **Trade-offs**: Prevents context bloat, forces good documentation, simulates team handoffs

### Completion Tracking with jq
```bash
# Count completed stories
jq '[.userStories[] | select(.passes == true)] | length' prd.json

# Find next story
jq -r '.userStories[] | select(.passes == false) |
  select(.dependencies | all($status_map[.] == true)) |
  .id' | head -1

# Check for completion signal
grep -q '<promise>COMPLETE</promise>' output.txt
```

### Story Selection Algorithm
1. **Filter incomplete**: `passes: false`
2. **Check dependencies met**: All dependency IDs have `passes: true`
3. **Sort by priority**: high > medium > low
4. **Select highest priority**: First match wins
5. **Exit when complete**: All stories have `passes: true`

### Configuration Parameters
```bash
./ralph-loop.sh [MAX_ITERATIONS] [MAX_STORIES] [MAX_API_RETRIES]

# Examples
./ralph-loop.sh 20 3 5    # 20 iterations, 3 stories, 5 API retries
./ralph-loop.sh 10        # 10 iterations, all stories, 3 API retries (defaults)
```

### Failure Handling
- **Quality check failures**: Agent retries within iteration, story stays `passes: false`
- **Implementation failures**: No commit, next iteration picks same story with fresh context
- **Max iterations reached**: Exit with error, user must intervene
- **API rate limits**: Exponential backoff with retry logic

---

## 6. Error Handling Patterns

### Shell Script Error Handling
```bash
# Standard pattern
set -e                    # Exit on error
# ... commands ...
exit 0                    # Explicit success

# Try-catch pattern (when set -e conflicts with validation)
set +e
command_that_might_fail
exit_code=$?
set -e
if [ $exit_code -ne 0 ]; then
  # Handle error
fi
```

### Error Detection and Return Codes
- **0 = success**: Standard convention
- **1 = failure**: General error
- **2 = skip/warning**: Non-critical issue
- **Write errors to stderr**: `>&2` to separate from normal output
- **Validate separately**: File existence, readability, content format

### API Error Handling
```bash
# Error type detection
detect_api_error() {
  output=$1
  if echo "$output" | grep -qi "rate limit\|429\|too many requests"; then
    return 1  # Rate limit
  elif echo "$output" | grep -qi "500\|503\|timeout"; then
    return 2  # Server error
  elif echo "$output" | grep -qi "401\|403\|unauthorized"; then
    return 3  # Auth error
  fi
  return 0  # No error
}

# Exponential backoff
calculate_backoff() {
  attempt=$1
  base_delay=5
  delay=$((base_delay * (2 ** (attempt - 1))))
  [ $delay -gt 60 ] && delay=60  # Cap at 60 seconds
  echo $delay
}
```

### Network Resilience
- **Retry logic with exponential backoff**: 3 attempts with 2-second delays
- **Fallback to cached versions**: `.skill-cache/` directory (gitignored)
- **Interactive prompts for failures**: Retry, local path, skip, abort
- **Connectivity checks**: `ping -c 1 -W 2 github.com`
- **Robust curl flags**: `-fsSL --connect-timeout 10 --max-time 30`

### Validation Error Accumulation
```bash
# Don't exit on first error - accumulate all errors
VALIDATION_ERRORS=()

validate_field() {
  if ! jq -e 'has("field")' file.json > /dev/null; then
    VALIDATION_ERRORS+=("Missing field: field")
  fi
}

# Final check
if [ ${#VALIDATION_ERRORS[@]} -gt 0 ]; then
  for error in "${VALIDATION_ERRORS[@]}"; do
    echo "ERROR: $error" >&2
  done
  exit 1
fi
```

---

## 7. PRD Validation Patterns

### Validation Checks
1. **JSON syntax**: `jq empty prd.json`
2. **Required root fields**: project, version, qualityChecks, userStories
3. **User story structure**: id, title, description, acceptanceCriteria, priority, passes
4. **Dependency references**: All dependency IDs exist in userStories array
5. **Circular dependencies**: DFS to detect cycles

### jq Patterns
```bash
# Check field existence (not value)
jq -e 'has("field")' file.json

# Validate array length
jq '.userStories | length' prd.json

# Check all dependencies exist
jq -r '.userStories[] | .dependencies[]?' prd.json | while read dep; do
  jq -e ".userStories[] | select(.id == \"$dep\")" prd.json > /dev/null
done
```

### Gotchas
- **jq -e with boolean false**: Returns exit code 1 when field value is `false` (use `has("field")` instead)
- **set -e with validation functions**: Return 1 causes immediate exit (use error accumulation instead)
- **Circular dependency detection**: DFS tracks visited path to show full cycle

---

## 8. Bash 3.2 Compatibility (macOS)

### Cross-Platform Patterns
```bash
# File size
if [[ "$OSTYPE" == "darwin"* ]]; then
  file_size=$(stat -f%z "$file")    # macOS
else
  file_size=$(stat -c%s "$file")    # Linux
fi

# File modification time
if [[ "$OSTYPE" == "darwin"* ]]; then
  mtime=$(stat -f %m "$file")       # macOS
else
  mtime=$(stat -c %Y "$file")       # Linux
fi

# Date calculations
if [[ "$OSTYPE" == "darwin"* ]]; then
  cutoff=$(date -v-30d +%Y-%m-%d)   # macOS
else
  cutoff=$(date -d "30 days ago" +%Y-%m-%d)  # Linux
fi

# Disk space
if [[ "$OSTYPE" == "darwin"* ]]; then
  df -k / | awk 'NR==2 {print int($4/1024)}'  # macOS (MB)
else
  df -BM / | awk 'NR==2 {print int($4)}'      # Linux (MB)
fi
```

### Bash 3.2 Limitations
- **No associative arrays**: Use case statements instead
- **grep -c behaves differently**: Use `grep | wc -l | tr -d ' '` for portable line counting
- **sed -i differences**: Use `sed -i.bak` for cross-platform compatibility
- **Simple conditionals**: `[ -f "$file" ]` for existence checks
- **Avoid modern features**: String manipulation, process substitution

### Portable Patterns
```bash
# Line counting
count=$(grep "pattern" file | wc -l | tr -d ' ')

# In-place editing
sed -i.bak 's/old/new/g' file

# Command existence
if command -v git > /dev/null; then
  # git available
fi

# Configuration parsing
value=$(grep "^KEY=" config | cut -d'=' -f2)
```

---

## 9. One Active Artifact Pattern (CRITICAL)

### Anti-Pattern Identified
- **Wrong**: Multiple versions of "the same file" (prd.json, prd-simplification.json)
- **Wrong solution**: Changing code to switch files (`PRD_FILE="prd-simplification.json"`)
- **Correct solution**: ONE active artifact + archive pattern, NO code changes

### Implementation
1. **Archive old version**: `./lib/archive-prd.sh`
2. **Rename new to canonical name**: `mv prd-new.json prd.json`
3. **Code remains unchanged**: Ralph always reads `prd.json`

### Principle
- **If modifying code to switch contexts, you're solving it wrong**
- **Best fix requires zero code changes**: The solution that changes no code is often the right one
- **Stable interfaces**: The filename `prd.json` is the stable interface - never change it
- **Context switching via data, not code**: Switch projects by archiving/renaming files

### Archive Structure
- **Directory naming**: Use timestamps not versions (`build-2026-01-30` not `build-v2`)
- **Archive contents**: Complete context (prd.json, progress.txt, tasks/, .ralph-stats.json)
- **Archive log**: Maintain `archive/archive-log.txt` for history trail
- **Automation**: Helper scripts with `--dry-run`, `--project-name` options

---

## 10. Documentation Patterns

### Comprehensive Guides Structure
- **Table of contents**: For navigation (long docs)
- **Progressive disclosure**: Quick answer → paragraph → full guide
- **Concrete examples**: Multiple project types, before/after, good/bad
- **Troubleshooting section**: Symptom → diagnosis → solution
- **Cross-references**: Link from multiple entry points
- **Best practices section**: Do's and don'ts with concrete examples

### Directory-Level AGENTS.md
- **Architecture patterns** used in this directory
- **Key dependencies** and their purposes
- **Testing patterns**
- **Common pitfalls**
- **Only genuinely reusable knowledge**, not temporary notes

### Skills Documentation (SKILL.md)
- **What** it is
- **Why** use it
- **When** to use it (and when NOT to)
- **How** to use it
- **Examples** with code
- **Integration** with template workflow
- **Resources** (GitHub links, official docs)

---

## Notes

These patterns were extracted from 152KB of progress.txt covering 30+ user stories. They represent real solutions to real problems encountered during autonomous development.

For detailed implementation context, see:
- `progress.txt` - Full iteration history (archived to `archive/build-2026-01/` when this template is reset)
- `CLAUDE.md` - Agent workflow that uses these patterns
- `GUIDE.md` - User-facing documentation
- `lib/` - Scripts implementing these patterns
