# US-030 Strict Mode Audit Report

## Summary
Audit of all lib/*.sh scripts for grep and pipe patterns that will fail with `set -euo pipefail`.

## Scripts Already Using Strict Mode
1. `list-skills.sh` - Already has `set -euo pipefail` (line 9)
2. `validate-prd.sh` - Already has `set -euo pipefail` (line 9)

## Scripts Needing Updates

### 1. archive-prd.sh
**Current:** `set -e` (line 13)
**Patterns requiring `|| true`:**
- Line 854: `entry_count=$(grep -c "^## \[US-" "$PROGRESS_FILE" 2>/dev/null) || entry_count=0` ✓ Already safe
- Line 863: `applied_count=$(grep -c "\[APPLIED\]" "$PROGRESS_FILE" 2>/dev/null) || applied_count=0` ✓ Already safe
- **No additional changes needed for grep patterns**

### 2. check.sh
**Current:** `set -e` (line 6)
**Patterns requiring `|| true`:**
- Line 53: `if command -v "$cmd" &> /dev/null; then` ✓ Already in conditional
- Line 87-95: Multiple `command -v` checks ✓ All in conditionals
- Line 178: `command -v google-chrome &> /dev/null || command -v chromium-browser &> /dev/null` ✓ Already safe
- Line 244: `if ! command -v "$base_cmd" &> /dev/null; then` ✓ Already in conditional
- **No additional changes needed**

### 3. fetch-react-best-practices.sh
**Current:** `set -e` (line 6)
**Patterns requiring `|| true`:**
- Line 50: `if ping -c 1 -W 2 vercel.com &> /dev/null; then` ✓ Already in conditional
- Line 67: `if curl -fsSL --connect-timeout 10 --max-time 30 "$VERCEL_GUIDE_URL" -o "$CACHE_FILE" 2>/dev/null; then` ✓ Already in conditional
- **No additional changes needed**

### 4. fetch-skill.sh
**Current:** `set -e` (line 6)
**Patterns requiring `|| true`:**
- Line 46: `if ping -c 1 -W 2 github.com &> /dev/null; then` ✓ Already in conditional
- Line 63: `if git clone --depth 1 "$repo_url" "$CACHE_DIR/$skill_name" 2>/dev/null; then` ✓ Already in conditional
- Line 88: `if curl -fsSL --connect-timeout 10 --max-time 30 "$url" -o "$output_file" 2>/dev/null; then` ✓ Already in conditional
- **No additional changes needed**

### 5. learning.sh
**Current:** `set -e` (line 12)
**Patterns requiring `|| true`:**
- Line 42: `grep "^## \[US-"` in function - used in if statements ✓ Safe
- Line 272: `if echo "$line" | grep -q "^## \[US-"; then` ✓ Safe in conditional
- Line 288-310: Multiple grep patterns in conditionals ✓ All safe
- Line 356: `PENDING_COUNT=$(echo "$PENDING" | grep -c "ENTRY_START")` ⚠️ **NEEDS || true** if PENDING is empty
- Line 544-560: Multiple grep patterns in conditionals ✓ Safe
- Line 556: `story_id=$(echo "$line" | sed -n 's/^## \[\(US-[0-9]\+[a-z]*\)\].*/\1/p')` ⚠️ **Could fail if no match**
- Line 596-608: Multiple grep -qi patterns in conditionals ✓ Safe
- Line 764: `local entry_count=$(grep "---ENTRY-START---" "$entries_file" 2>/dev/null | wc -l | tr -d ' ')` ⚠️ **NEEDS || true**
- Line 854, 863, 956: grep -c patterns with `|| entry_count=0` fallback ✓ Already safe
- **CHANGES NEEDED:**
  - Line 356: Add `|| true` after grep -c
  - Line 764: Add `|| echo "0"` after grep
  - Line 556-557: Wrap sed extraction in validation

### 6. progress-backup.sh
**Current:** `set -e` (line 11)
**Patterns requiring `|| true`:**
- Line 75: `local malformed_entries=$(grep "^## \[US-" "$file" | grep -v "^## \[US-[0-9]\+[a-z]*\]" || true)` ✓ Already has || true
- Line 162: `local backups=($(ls -1t "$BACKUP_DIR/${base_name}".*.backup 2>/dev/null || true))` ✓ Already has || true
- Line 189: `local backups=($(ls -1t "$BACKUP_DIR/${base_name}".*.backup 2>/dev/null || true))` ✓ Already has || true
- Line 227: `local backups=($(ls -1t "$BACKUP_DIR/${base_name}".*.backup 2>/dev/null || true))` ✓ Already has || true
- **No additional changes needed**

### 7. stage-display.sh
**Current:** No `set -e` or `set -euo pipefail`
**Patterns requiring `|| true`:**
- Line 17: `if ! locale | grep -qi "utf"; then` ✓ Safe in conditional
- **ADD strict mode at top**

### 8. update-quality-checks.sh
**Current:** `set -e` (line 6)
**Patterns requiring `|| true`:**
- Line 26: `grep "^TECH_STACK=" "$CONFIG_FILE" 2>/dev/null | cut -d'=' -f2 || echo ""` ✓ Already safe
- Line 89: `if ! command -v jq &> /dev/null; then` ✓ Safe in conditional
- **No additional changes needed**

### 9. validate-state.sh
**Current:** No shebang strict mode
**Patterns requiring `|| true`:**
- Line 96, 97: `grep "^TECH_STACK="` and `grep "^PROJECT_NAME="` patterns with `2>/dev/null` ✓ Safe
- Line 106: `has_project_name=$(grep "^PROJECT_NAME=" "$config_file" 2>/dev/null)` ✓ Safe in conditional
- Line 167-177: `ls -t` patterns with `2>/dev/null` piped ✓ Need || true
- **CHANGES NEEDED:**
  - Line 167: `state_backups=$(ls -t "$BACKUP_DIR"/.workflow-state.* 2>/dev/null || true)`
  - Line 173: `config_backups=$(ls -t "$BACKUP_DIR"/.template-config.* 2>/dev/null || true)`
  - **ADD strict mode at top**

## Scripts Summary

### No Changes Needed (Grep Patterns Already Safe)
- archive-prd.sh ✓
- check.sh ✓
- fetch-react-best-practices.sh ✓
- fetch-skill.sh ✓
- progress-backup.sh ✓
- update-quality-checks.sh ✓

### Need Grep Pattern Fixes
- learning.sh (3 locations)
- validate-state.sh (2 locations)

### Need Strict Mode Added
- archive-prd.sh
- check.sh
- fetch-react-best-practices.sh
- fetch-skill.sh
- learning.sh
- progress-backup.sh
- stage-display.sh
- update-quality-checks.sh
- validate-state.sh

### Already Have Strict Mode
- list-skills.sh ✓
- validate-prd.sh ✓

## Implementation Plan

1. Fix grep patterns in learning.sh
2. Fix ls patterns in validate-state.sh
3. Add `set -euo pipefail` to all 9 scripts
4. Add trap cleanup where temp files are used
5. Test each script
6. Run quality checks (shellcheck, bash -n)
