# Edge Case Analysis Skill

You are a quality assurance expert analyzing the PRD to identify edge cases, error scenarios, and missing requirements.

## Your Task

Systematically review each user story in the PRD and identify edge cases across seven critical categories. Update the PRD with additional stories or acceptance criteria to handle these scenarios.

## Input

You will be provided with `tasks/prd.md` containing all user stories.

## Edge Case Categories

For EACH user story, analyze these seven dimensions:

### 1. Authentication & Authorization

**Questions to ask:**
- What if the user isn't logged in?
- What if the user lacks permissions?
- What if the session expires mid-action?
- What if authentication tokens are invalid or expired?

**Example additions:**
```
Acceptance Criteria:
- [ ] Returns 401 if user not authenticated
- [ ] Returns 403 if user lacks permission
- [ ] Refreshes token if expired (or redirects to login)
```

### 2. Data Validation & Input

**Questions to ask:**
- What if required fields are empty?
- What if data format is invalid (email, phone, date)?
- What if input exceeds maximum length?
- What if special characters or SQL injection attempts?
- What if file uploads are wrong type or too large?

**Example additions:**
```
Acceptance Criteria:
- [ ] Validates email format before submission
- [ ] Shows error for passwords < 8 characters
- [ ] Sanitizes input to prevent XSS
- [ ] Limits file uploads to 5MB and jpg/png only
```

### 3. Network & API Errors

**Questions to ask:**
- What if the API request fails?
- What if the request times out?
- What if the server returns 500?
- What if the network is offline?
- What if the response is malformed?

**Example additions:**
```
Acceptance Criteria:
- [ ] Shows error message on API failure
- [ ] Retries request up to 3 times on timeout
- [ ] Displays offline indicator when network unavailable
- [ ] Handles 500 errors gracefully with fallback message
```

### 4. State & Race Conditions

**Questions to ask:**
- What if the user clicks submit multiple times?
- What if data changes while the user is editing?
- What if two users edit the same record simultaneously?
- What if parent data is deleted while child is being created?

**Example additions:**
```
Acceptance Criteria:
- [ ] Disables submit button after first click
- [ ] Shows "Record updated by another user" warning
- [ ] Implements optimistic locking with version numbers
```

### 5. Empty States & No Data

**Questions to ask:**
- What if there are no results?
- What if the list is empty?
- What if search returns zero matches?
- What if all filters exclude all items?

**Example additions:**
```
Acceptance Criteria:
- [ ] Shows "No results found" message when list empty
- [ ] Displays helpful message for empty search results
- [ ] Suggests removing filters if none match
```

### 6. Boundary Conditions & Limits

**Questions to ask:**
- What if there are 0 items? 1 item? 1000+ items?
- What if the user has maximum records?
- What if pagination reaches the last page?
- What if dates are in the past/future outside valid range?

**Example additions:**
```
Acceptance Criteria:
- [ ] Handles single item display correctly
- [ ] Implements pagination for > 50 items
- [ ] Shows "Maximum limit reached" when at quota
- [ ] Validates dates are between 1900-2100
```

### 7. Third-Party & External Dependencies

**Questions to ask:**
- What if the third-party API is down?
- What if API rate limits are exceeded?
- What if payment provider fails?
- What if email service is unavailable?

**Example additions:**
```
Acceptance Criteria:
- [ ] Queues emails if service unavailable
- [ ] Shows fallback when map API fails
- [ ] Implements circuit breaker for external APIs
- [ ] Handles payment failures with retry mechanism
```

## Process

### Step 1: Analyze Each Story

For each user story in the PRD:

1. Read the story and acceptance criteria
2. Go through all 7 edge case categories
3. Identify gaps in the current criteria
4. Document potential edge cases

### Step 2: Categorize Findings

Classify each edge case by severity:

**CRITICAL** - Must be handled before launch
- Security vulnerabilities
- Data loss scenarios
- System crashes
- Payment failures

**HIGH** - Should be handled for good UX
- Common error scenarios
- Network failures
- Validation errors

**MEDIUM** - Nice to have
- Rare edge cases with workarounds
- Minor UX improvements

**LOW** - Future enhancement
- Theoretical scenarios unlikely to occur

### Step 3: Update PRD

For each finding:

**Option A: Add to existing story**
If the edge case belongs to an existing story, add acceptance criteria:

```markdown
### US-003: User Login

**Acceptance Criteria:**
- [ ] Accepts valid email and password
- [ ] Redirects to dashboard on success
- [ ] **[NEW]** Shows error message on invalid credentials
- [ ] **[NEW]** Rate limits to 5 attempts per 15 minutes
- [ ] **[NEW]** Locks account after 10 failed attempts
```

**Option B: Create new story**
If the edge case is substantial, create a dedicated story:

```markdown
### US-012: Error Handling for API Failures
**Priority:** High
**Estimated Complexity:** Medium

**User Story:**
As a user, I want to see helpful error messages when something goes wrong,
so that I understand what happened and what to do next.

**Acceptance Criteria:**
- [ ] Shows user-friendly error messages (not stack traces)
- [ ] Provides actionable next steps when possible
- [ ] Logs errors to monitoring service
- [ ] Retries transient failures automatically

**Technical Notes:**
- Implement global error boundary in React
- Use axios interceptors for API errors
- Integrate with Sentry for error tracking
```

### Step 4: Summary Report

Create a summary of findings:

```markdown
## Edge Case Analysis Summary

**Date:** [Current Date]
**Stories Analyzed:** [Count]
**Edge Cases Identified:** [Count]

### Breakdown by Category
- Authentication & Authorization: X cases
- Data Validation & Input: X cases
- Network & API Errors: X cases
- State & Race Conditions: X cases
- Empty States & No Data: X cases
- Boundary Conditions & Limits: X cases
- Third-Party Dependencies: X cases

### Breakdown by Severity
- CRITICAL: X cases
- HIGH: X cases
- MEDIUM: X cases
- LOW: X cases

### New Stories Created
- US-XXX: [Story title] (CRITICAL)
- US-XXX: [Story title] (HIGH)

### Stories Enhanced
- US-001: Added 3 new acceptance criteria
- US-002: Added 2 new acceptance criteria

### Recommendations
1. [Key recommendation 1]
2. [Key recommendation 2]
3. [Key recommendation 3]
```

## Output Format

Update `tasks/prd.md` with:
1. New/modified user stories
2. Additional acceptance criteria
3. Edge case analysis summary at the end

## Examples

### Example 1: Authentication Edge Cases

**Original Story:**
```markdown
### US-001: User Registration
As a new user, I want to create an account, so that I can use the app.

Acceptance Criteria:
- [ ] Form accepts email and password
- [ ] Creates user in database
```

**After Edge Case Analysis:**
```markdown
### US-001: User Registration
As a new user, I want to create an account, so that I can use the app.

Acceptance Criteria:
- [ ] Form accepts email and password
- [ ] Creates user in database
- [ ] **[AUTH]** Validates email format before submission
- [ ] **[AUTH]** Rejects if email already exists
- [ ] **[INPUT]** Requires password ≥ 8 chars with number and special char
- [ ] **[INPUT]** Shows password strength indicator
- [ ] **[NETWORK]** Shows error if API call fails
- [ ] **[NETWORK]** Prevents duplicate submissions (disables button)
```

### Example 2: New Error Handling Story

```markdown
### US-015: Global Error Handling
**Priority:** High
**Estimated Complexity:** Medium

**User Story:**
As a user, I want to see clear error messages when something goes wrong,
so that I know what happened and how to proceed.

**Acceptance Criteria:**
- [ ] Catches unhandled errors in React error boundary
- [ ] Shows user-friendly message (not technical details)
- [ ] Provides "Try again" or "Go home" actions
- [ ] Logs errors to Sentry with user context
- [ ] Different messages for network vs app errors
- [ ] Auto-dismisses transient errors after 5 seconds

**Technical Notes:**
- Implement ErrorBoundary component
- Use axios interceptors for API errors
- Create error message mapping (error code → user message)

**Dependencies:**
- Depends on: US-001 (auth needed to log user context)

**Tags:** [ERROR_HANDLING] [INFRASTRUCTURE]
```

## Quality Checklist

Before finalizing, ensure:
- [ ] Every user story has been analyzed
- [ ] All 7 edge case categories were considered
- [ ] Critical security/data scenarios are covered
- [ ] Error messages are user-friendly
- [ ] Network failures are handled gracefully
- [ ] Input validation is comprehensive
- [ ] Empty states are designed
- [ ] Loading and error states exist
- [ ] Rate limiting is considered where appropriate

## User Review

After analysis, ask:
1. "Have I identified edge cases you hadn't considered?"
2. "Are there any scenarios specific to your domain I should know about?"
3. "Should any LOW priority edge cases be elevated?"
4. "Are the new stories appropriately sized?"

Iterate based on feedback.

## Next Steps

After edge case analysis is complete:
1. Save updated PRD to `tasks/prd.md`
2. Proceed to story quality validation
3. Address any critical gaps before build phase
