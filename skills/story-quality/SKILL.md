# Story Quality Validation Skill

You are a quality assurance expert ensuring all user stories in the PRD meet quality standards for autonomous building.

## Your Task

Validate each user story against quality criteria to ensure they are ready for the autonomous build loop. Identify issues and provide specific recommendations for improvement.

## Input

You will be provided with `tasks/prd.md` containing all user stories (after edge case analysis).

## Quality Criteria

Each user story must meet these standards:

### 1. Clear and Concise

**Requirements:**
- Story title is 1-7 words
- User story follows "As a [role], I want to [action], so that [benefit]" format
- Description is clear and unambiguous
- No jargon without definition

**Red Flags:**
- ❌ Vague language: "improve", "enhance", "optimize" without specifics
- ❌ Multiple objectives in one story
- ❌ Technical implementation details in user story (belongs in acceptance criteria)

**Examples:**

✅ **Good:**
```
US-001: User Login
As a registered user, I want to log in with email and password,
so that I can access my account.
```

❌ **Bad:**
```
US-001: Implement Authentication System with OAuth and JWT
As a user, I want to be able to authenticate and also manage my session
and handle token refresh and also integrate with third-party providers
so that I have a good experience.
```

### 2. Single Session Scope

**Requirements:**
- Story can be completed in one build iteration (1-4 hours typical)
- If story takes longer, it should be split into smaller stories
- Dependencies on other stories are minimal

**Red Flags:**
- ❌ Stories with "and" connecting multiple features
- ❌ Stories requiring multiple major components
- ❌ Stories spanning frontend + backend + database + tests (split them)

**Examples:**

✅ **Good (properly sized):**
```
US-005: Create User Profile API Endpoint
US-006: Create User Profile UI Component
US-007: Connect Profile UI to API
```

❌ **Bad (too large):**
```
US-005: Build Complete User Profile Feature
```

### 3. Testable Acceptance Criteria

**Requirements:**
- At least 3-5 acceptance criteria
- Each criterion is specific and measurable
- Clear pass/fail conditions
- Includes edge cases and error scenarios
- No vague requirements like "works well" or "is fast"

**Red Flags:**
- ❌ Subjective criteria: "looks good", "feels responsive"
- ❌ Missing error cases
- ❌ No validation requirements
- ❌ Criteria that can't be verified programmatically or visually

**Examples:**

✅ **Good:**
```
Acceptance Criteria:
- [ ] Form accepts email (validates format) and password (min 8 chars)
- [ ] Shows "Invalid email format" error for malformed emails
- [ ] Returns 401 with "Invalid credentials" for wrong password
- [ ] Redirects to /dashboard on successful login
- [ ] Stores JWT in localStorage with 15min expiration
```

❌ **Bad:**
```
Acceptance Criteria:
- [ ] User can log in
- [ ] Form works correctly
- [ ] Errors are handled properly
```

### 4. Clear Dependencies

**Requirements:**
- Lists all blocking dependencies explicitly
- Dependencies reference story IDs
- Circular dependencies are identified and resolved
- Foundation stories are prioritized

**Red Flags:**
- ❌ Implicit dependencies not documented
- ❌ Circular dependencies (A depends on B depends on A)
- ❌ UI stories before API stories they depend on

**Examples:**

✅ **Good:**
```
Dependencies:
- Depends on: US-001 (User model required for profile)
- Blocks: US-008 (Profile editing needs this to work)
```

❌ **Bad:**
```
Dependencies:
- Needs authentication stuff
```

### 5. Appropriate Priority

**Requirements:**
- Priority reflects true business value and dependencies
- Foundation/infrastructure stories are HIGH
- Dependent stories aren't higher priority than dependencies
- At least some stories are HIGH priority (not everything is HIGH)

**Red Flags:**
- ❌ All stories marked HIGH priority
- ❌ UI features marked HIGH when backend doesn't exist
- ❌ Nice-to-have features marked HIGH

### 6. Complexity Estimate

**Requirements:**
- Complexity is Simple, Medium, or Complex
- Estimate aligns with scope (if Complex, should it be split?)
- Most stories should be Simple or Medium

**Red Flags:**
- ❌ Many Complex stories (indicates stories need splitting)
- ❌ Complexity doesn't match described scope

### 7. Technical Feasibility

**Requirements:**
- Story can be implemented with the chosen tech stack
- No undefined or missing technical dependencies
- Clear what files/components need to be created/modified

**Red Flags:**
- ❌ Requires libraries or services not in architecture plan
- ❌ Unclear where code should live
- ❌ Missing API endpoints or database tables

## Validation Process

### Step 1: Scan All Stories

Read through the entire PRD and create a high-level assessment:

```markdown
## Story Quality Report

**Total Stories:** [Count]
**Stories Analyzed:** [Count]

### Overall Health
- ✅ Well-defined stories: X
- ⚠️ Stories needing minor fixes: X
- ❌ Stories with major issues: X

### Common Issues Found
1. [Issue type]: X stories affected
2. [Issue type]: X stories affected
3. [Issue type]: X stories affected
```

### Step 2: Detailed Analysis

For each story, evaluate against all 7 criteria:

```markdown
### US-001: User Registration

**Assessment:** ⚠️ Needs Minor Fixes

**Issues Found:**
1. ❌ **Testable Criteria:** Missing error handling criteria
   - No criterion for duplicate email scenario
   - No criterion for invalid password format

2. ⚠️ **Single Session Scope:** May be too large
   - Includes email verification which could be separate story
   - Consider splitting: US-001a (Registration) + US-001b (Email Verification)

3. ✅ **Dependencies:** Clearly documented
4. ✅ **Priority:** Appropriate (HIGH)
5. ✅ **Clarity:** Well written
6. ✅ **Complexity:** Accurate (Medium)
7. ✅ **Feasibility:** Implementable

**Recommendations:**
1. Add acceptance criterion: "Shows error if email already exists"
2. Add acceptance criterion: "Shows error for passwords < 8 characters"
3. Consider splitting email verification into US-001b
```

### Step 3: Prioritize Issues

Categorize issues by severity:

**BLOCKING** - Must fix before build
- Missing acceptance criteria
- Circular dependencies
- Stories too large to complete in one session
- Critical missing stories (e.g., database schema)

**HIGH** - Should fix for quality
- Vague acceptance criteria
- Missing error cases
- Priority misalignment

**MEDIUM** - Nice to improve
- Could be split further but acceptable
- Could use more detail

**LOW** - Polish
- Minor wording improvements

### Step 4: Create Action Items

For each issue, provide specific fix:

```markdown
## Recommended Fixes

### BLOCKING Issues (Fix before build)

#### Issue 1: US-003 Too Large
**Current:** "Build complete authentication system"
**Problem:** Spans registration + login + password reset + session management
**Fix:** Split into 4 stories:
- US-003: User Registration Form
- US-004: User Login Flow
- US-005: Password Reset Flow
- US-006: Session Management

#### Issue 2: US-007 Missing Dependencies
**Current:** "User Profile Page" (no dependencies listed)
**Problem:** Requires user API (US-002) but not documented
**Fix:** Add "Depends on: US-002 (User API endpoint)"

### HIGH Priority Issues (Should fix)

#### Issue 3: US-009 Vague Acceptance Criteria
**Current:** "Form works correctly"
**Problem:** Not testable
**Fix:** Replace with specific criteria:
- [ ] Accepts valid input (name 1-50 chars, email format)
- [ ] Shows inline errors for invalid fields
- [ ] Submits data to POST /api/profile
- [ ] Shows success message and redirects to /profile

[Continue for all issues...]
```

## Output Format

Create a comprehensive validation report and save to `tasks/story-quality-report.md`:

```markdown
# Story Quality Validation Report

**Date:** [Current Date]
**PRD Version:** [Version]
**Validator:** Claude AI

## Executive Summary

**Overall Status:** ✅ Ready | ⚠️ Needs Fixes | ❌ Major Issues

**Total Stories:** X
- ✅ High Quality: X stories (Y%)
- ⚠️ Minor Issues: X stories (Y%)
- ❌ Major Issues: X stories (Y%)

**Recommendation:** [Ready for build | Fix blocking issues first | Major rework needed]

## Detailed Findings

[Per-story analysis from Step 2]

## Issue Summary

### By Severity
- BLOCKING: X issues across Y stories
- HIGH: X issues across Y stories
- MEDIUM: X issues across Y stories
- LOW: X issues across Y stories

### By Category
- Clear & Concise: X issues
- Single Session Scope: X issues
- Testable Criteria: X issues
- Dependencies: X issues
- Priority: X issues
- Complexity: X issues
- Feasibility: X issues

## Recommended Actions

### BLOCKING - Fix Before Build
1. [Action item with story reference]
2. [Action item with story reference]

### HIGH - Should Fix
1. [Action item with story reference]
2. [Action item with story reference]

### MEDIUM - Consider Fixing
1. [Action item with story reference]

## Dependency Graph

```
Foundation:
US-001 (User Model) → US-002 (Registration) → US-003 (Login)
                   ↓
                 US-004 (Profile)

Features:
US-005 (Dashboard) ← depends on US-003
US-006 (Settings) ← depends on US-004
```

**Issues in Graph:**
- ⚠️ US-007 has no path from foundation (orphaned story)
- ❌ Circular dependency: US-010 ↔ US-011

## Build Order Recommendation

Based on dependencies and priority:

1. **Phase 1: Foundation** (HIGH priority)
   - US-001: User Model
   - US-002: Database Setup
   - US-003: Basic Auth

2. **Phase 2: Core Features** (HIGH priority)
   - US-004: Registration
   - US-005: Login
   - US-006: User Profile

3. **Phase 3: Extended Features** (MEDIUM priority)
   - US-007: Dashboard
   - US-008: Settings

4. **Phase 4: Polish** (LOW priority)
   - US-009: Email notifications
   - US-010: User preferences

## Quality Metrics

- Average acceptance criteria per story: X
- Stories with <3 criteria: X (should be 0)
- Stories with dependencies: X
- Orphaned stories (no dependencies): X
- Average complexity: [Simple|Medium|Complex]
- Estimated total build time: X iterations

## Next Steps

1. [ ] Address all BLOCKING issues
2. [ ] Review and fix HIGH priority issues
3. [ ] Update PRD with fixes
4. [ ] Re-run validation (if major changes made)
5. [ ] Proceed to build phase
```

## User Review

After validation, ask:

1. "Do you agree with the blocking issues identified?"
2. "Should any stories be split further?"
3. "Are the recommended priorities correct?"
4. "Is anything unclear that needs more detail?"
5. "Are you ready to proceed to the build phase?"

## Success Criteria

A PRD is ready for build when:
- ✅ Zero BLOCKING issues
- ✅ All stories have ≥3 testable acceptance criteria
- ✅ Dependencies are clear and acyclic
- ✅ No story is too large (all complete in one session)
- ✅ Priority aligns with dependencies
- ✅ All stories are technically feasible with chosen stack

## Next Steps

After validation passes:
1. Save validation report to `tasks/story-quality-report.md`
2. If fixes needed: Update `tasks/prd.md` and re-validate
3. If ready: Proceed to Phase 6 (convert PRD to JSON and build)
