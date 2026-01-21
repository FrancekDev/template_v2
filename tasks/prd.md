# Product Requirements Document

## Product Overview

**Product Name:** Universal Project Template with Autonomous Workflow
**Version:** 1.1
**Date:** 2026-01-21
**Status:** Ready for Build (Edge Cases Added)

### Vision

A lightweight, self-improving project template that transforms the way developers start new projects. Clone the repository, run a single command, and get from idea to coding in under 5 minutes. The template includes a complete 6-phase autonomous workflow system, pre-integrated skills for common tasks, and a self-updating mechanism that learns and improves from each project iteration. Built to be simple, flexible, budget-conscious, and framework-agnostic.

### Target Users

**Primary User:**
- Mid-experienced developers who frequently start new projects
- May not be CLI/git experts - need simple, user-friendly tools
- Value speed, efficiency, and best practices
- Want to focus on building, not configuring

**Secondary Users:**
- Other developers seeking a battle-tested template with autonomous workflow capabilities
- Teams looking for consistent project structure and practices

### Success Criteria

**Primary Metrics:**
1. **Time to Start:** Clone → workflow → coding in under 5 minutes
2. **Self-Improvement:** Skills and documentation improve measurably after each project
3. **Low Maintenance:** Minimal manual fixes or updates required
4. **Resource Efficiency:** Minimal token/context consumption, fast execution

**Definition of "Done" for v1:**
- Can clone template and run workflow.sh successfully
- Complete all 6 workflow phases for a new project
- Skills are integrated and functional
- Self-updating mechanism works with user approval
- Template works on macOS with Bash 3.2+
- Documentation is clear and complete

---

## User Stories

### US-001: Fix Workflow Shell Compatibility
**Priority:** High | **Complexity:** Simple
**Status:** ✅ COMPLETE

**User Story:**
As a macOS user, I want the workflow.sh script to run without errors, so that I can use the template on macOS's default Bash 3.2.

**Acceptance Criteria:**
- [x] Script runs on Bash 3.2+ without associative array errors
- [x] All phase functions work correctly
- [x] State tracking works across workflow runs

**Technical Notes:**
- Replaced `declare -A` with functions (get_phase_name, get_phase_file)
- Tested on macOS with Bash 3.2

---

### US-002: Integrate Claudeception Skill
**Priority:** High | **Complexity:** Medium

**User Story:**
As a developer, I want the Claudeception skill integrated into my template, so that the system can automatically learn from each project and improve its skills over time.

**Acceptance Criteria:**
- [ ] Claudeception skill cloned/copied into skills/claudeception/
- [ ] SKILL.md file properly formatted and accessible
- [ ] Skill is loadable via Claude Code's Skill tool
- [ ] Documentation updated in WORKFLOW.md explaining how to use it
- [ ] Test the skill by extracting a learning from a sample session

**Technical Notes:**
- Source: https://github.com/blader/Claudeception
- Should be invoked automatically or on-demand during workflow
- Learnings stored in progress.txt with user approval

**Dependencies:**
- None

---

### US-003: Integrate Agent-Browser Skill
**Priority:** High | **Complexity:** Medium

**User Story:**
As a developer, I want browser automation capabilities in my template, so that I can build and test web applications with automated browser interactions.

**Acceptance Criteria:**
- [ ] Agent-browser skill integrated into skills/agent-browser/
- [ ] SKILL.md file properly formatted
- [ ] Dependencies documented (browser drivers, etc.)
- [ ] Example usage provided in documentation
- [ ] Tested with a simple browser automation task

**Technical Notes:**
- Source: https://github.com/rohunj/claude-build-workflow/tree/main/skills/agent-browser
- May require additional dependencies (Playwright, Puppeteer, etc.)
- Should handle headless and headed modes

**Dependencies:**
- None

---

### US-004: Integrate Compound-Engineering Skill
**Priority:** High | **Complexity:** Medium

**User Story:**
As a developer, I want compound engineering capabilities in my template, so that I can handle complex, multi-step engineering tasks efficiently.

**Acceptance Criteria:**
- [ ] Compound-engineering skill integrated into skills/compound-engineering/
- [ ] SKILL.md file properly formatted
- [ ] Documentation explains when to use this skill
- [ ] Example usage provided
- [ ] Tested with a multi-step engineering task

**Technical Notes:**
- Source: https://github.com/rohunj/claude-build-workflow/tree/main/skills/compound-engineering
- For complex tasks requiring multiple phases or dependencies
- Should work with the autonomous build system

**Dependencies:**
- None

---

### US-005: Add React Best Practices Integration
**Priority:** Medium | **Complexity:** Medium

**User Story:**
As a React developer, I want React best practices integrated into my template, so that my React projects follow current industry standards.

**Acceptance Criteria:**
- [ ] Create skills/react-best-practices/ directory
- [ ] Extract key practices from Vercel's React best practices guide
- [ ] Format as a SKILL.md file
- [ ] Include code examples and patterns
- [ ] Add to PRD generation phase as optional guidance

**Technical Notes:**
- Source: https://vercel.com/blog/introducing-react-best-practices
- Should be selectable during tech stack configuration
- Include patterns for hooks, components, performance, accessibility

**Dependencies:**
- Depends on: US-007 (tech stack selection)

---

### US-006a: Capture Learnings in progress.txt
**Priority:** High | **Complexity:** Medium

**User Story:**
As a developer, I want the system to automatically capture learnings during the build phase, so that insights from each project are recorded for future improvement.

**Acceptance Criteria:**
- [ ] Build phase (phase 6) appends learnings to progress.txt after each story completion
- [ ] Learnings include: story ID, date/time, what was done, patterns discovered, gotchas
- [ ] Format follows the structure defined in CLAUDE.md
- [ ] Triggered automatically at end of each story or on-demand via Claudeception skill
- [ ] Documentation explains what gets captured and why

**Technical Notes:**
- Use Claudeception skill for learning extraction
- Format: markdown with clear sections (What Was Done, Learnings for Future Iterations)
- Append-only operation (no modification of existing entries)
- Should capture both successes and failures

**Dependencies:**
- Depends on: US-002 (Claudeception integration)

---

### US-006b: User Review and Approval Workflow
**Priority:** High | **Complexity:** Simple

**User Story:**
As a developer, I want to review and approve learnings before they update skills, so that bad insights don't persist in my template.

**Acceptance Criteria:**
- [ ] Script/command to review pending learnings (e.g., `./review-learnings.sh`)
- [ ] Shows diff of proposed changes to SKILL.md or AGENTS.md files
- [ ] User can approve, reject, or edit before applying
- [ ] Rejected learnings are marked but kept in progress.txt for reference
- [ ] Clear CLI prompts guide user through review process

**Technical Notes:**
- Could be integrated into workflow.sh or standalone script
- Show before/after comparison of skill files
- Track approval status in progress.txt (e.g., [APPROVED], [REJECTED])
- Simple y/n prompts with option to edit

**Dependencies:**
- Depends on: US-006a (capturing learnings)

---

### US-006c: Apply Approved Updates to Skills
**Priority:** High | **Complexity:** Medium

**User Story:**
As a developer, I want approved learnings to automatically update relevant skill files, so that the template improves without manual editing.

**Acceptance Criteria:**
- [ ] System identifies which SKILL.md or AGENTS.md files need updates
- [ ] Applies approved learnings to correct files
- [ ] Updates are atomic (all or nothing, no partial updates)
- [ ] Creates backup of files before modification
- [ ] Logs all changes with timestamps
- [ ] Documentation explains how updates are applied

**Technical Notes:**
- Parse approved learnings from progress.txt
- Use pattern matching to identify relevant skills/directories
- Could use Edit tool or direct file manipulation
- Rollback mechanism if updates fail
- Consider using git commits for each update batch

**Dependencies:**
- Depends on: US-006b (review and approval)

---

### US-007: Add Tech Stack Selection During Workflow
**Priority:** High | **Complexity:** Complex

**User Story:**
As a developer, I want to select my tech stack during the workflow (early in phase 1 or 2), so that the template configures quality checks and best practices for my chosen technology.

**Acceptance Criteria:**
- [ ] workflow.sh prompts for tech stack selection during the workflow
- [ ] Options include: Node.js/TypeScript, Python, React/Next.js, Go, Documentation, Research/Data, Other/Agnostic
- [ ] Selection is stored in .template-config file
- [ ] Quality check commands are configured based on selection
- [ ] Relevant best practice skills are activated
- [ ] Documentation files reference appropriate tech stack patterns
- [ ] Can re-run selection to change tech stack

**Technical Notes:**
- Integrate into workflow.sh, triggered during phase 1 or early phase 2
- Create .template-config to store user preferences (tech_stack, quality_checks, etc.)
- Configure prd.json template with appropriate quality checks:
  - Node.js: `npm run typecheck`, `npm run lint`, `npm run test`
  - Python: `mypy .`, `pylint .`, `pytest`
  - React: `npm run typecheck`, `npm run lint`, `npm test`, `npm run build`
  - Documentation: markdown linting, spell check, link validation
  - Research/Data: script validation, data validation
  - Agnostic: Generic checks or user-defined
- Selection affects PRD generation and architecture planning

**Dependencies:**
- None

---

### US-008: Configure Quality Checks Based on Tech Stack
**Priority:** High | **Complexity:** Medium

**User Story:**
As a developer, I want quality checks automatically configured for my tech stack, so that I don't have to manually set up linting, type checking, and testing.

**Acceptance Criteria:**
- [ ] Quality checks in prd.json match selected tech stack
- [ ] Build phase (phase 6) runs appropriate commands
- [ ] Failed checks prevent commit (as per CLAUDE.md instructions)
- [ ] Documentation explains how to customize checks
- [ ] Works for at least: Node.js, Python, React

**Technical Notes:**
- Read tech stack from .template-config
- Update prd.json template with correct commands
- Ensure build loop respects quality gates
- Allow user override in prd.json

**Dependencies:**
- Depends on: US-007 (tech stack selection)

---

### US-009: Support Non-Code Project Types
**Priority:** Medium | **Complexity:** Medium

**User Story:**
As a content creator or researcher, I want to use this template for non-code projects like documentation or data analysis, so that I benefit from the workflow system even without writing code.

**Acceptance Criteria:**
- [ ] Tech stack selection includes "Documentation" and "Research/Data Analysis" options
- [ ] Non-code projects skip or modify quality checks appropriately
- [ ] PRD generation adapts to non-code deliverables
- [ ] Build phase handles non-code output (markdown, reports, etc.)
- [ ] Documentation explains non-code use cases

**Technical Notes:**
- Documentation projects: focus on content structure, spell-check, link validation
- Research projects: focus on data processing, analysis scripts, report generation
- Quality checks might be: markdown linting, spell check, link validation
- Build phase creates final deliverables (compiled docs, reports, etc.)

**Dependencies:**
- Depends on: US-007 (tech stack selection)

---

### US-010: Improve Workflow State Management
**Priority:** Medium | **Complexity:** Simple

**User Story:**
As a developer, I want clear visibility into which workflow phase I'm in and what's been completed, so that I can easily resume or restart the workflow.

**Acceptance Criteria:**
- [ ] .workflow-state file tracks current phase reliably
- [ ] workflow.sh displays progress clearly with checkmarks
- [ ] Can skip to any phase without breaking dependencies
- [ ] Reset option works correctly
- [ ] State persists across terminal sessions

**Technical Notes:**
- Already implemented, may need minor improvements
- Consider adding phase completion timestamps
- Warning when skipping phases that have dependencies

**Dependencies:**
- None

---

### US-011: Create Template Documentation Hub
**Priority:** High | **Complexity:** Medium

**User Story:**
As a new user, I want comprehensive documentation that explains how to use the template, so that I can get started quickly without confusion.

**Acceptance Criteria:**
- [ ] README.md covers: what it is, quick start, features, requirements
- [ ] WORKFLOW.md explains the 6-phase process in detail
- [ ] CLAUDE.md contains instructions for the autonomous agent
- [ ] Each skill has clear SKILL.md documentation
- [ ] CONTRIBUTING.md explains how to add new skills
- [ ] FAQ section addresses common issues

**Technical Notes:**
- README should be the entry point for new users
- Include screenshots or examples where helpful
- Link between docs for easy navigation
- Keep it concise but comprehensive

**Dependencies:**
- None (can start now)

---

### US-012: Add Skill Registry and Discovery
**Priority:** Low | **Complexity:** Medium

**User Story:**
As a developer, I want to see what skills are available in my template, so that I know what capabilities I can use.

**Acceptance Criteria:**
- [ ] skills/README.md lists all available skills
- [ ] Each skill has description, usage, and dependencies
- [ ] Command to list installed skills (e.g., `./list-skills.sh`)
- [ ] Skills are categorized (workflow, engineering, testing, etc.)
- [ ] Documentation explains how to add custom skills

**Technical Notes:**
- Simple catalog of skills/*/SKILL.md files
- Could be a bash script or markdown file
- Future: interactive skill browser

**Dependencies:**
- Depends on: US-002, US-003, US-004, US-005 (skills integrated)

---

### US-013: Optimize for Token Efficiency
**Priority:** Medium | **Complexity:** Medium

**User Story:**
As a budget-conscious developer, I want the template to minimize token usage, so that my API costs stay low.

**Acceptance Criteria:**
- [ ] Workflow phases use concise prompts
- [ ] Skills avoid unnecessary context loading
- [ ] Progress.txt consolidation prevents unbounded growth
- [ ] Documentation includes tips for reducing token usage
- [ ] Autonomous build loop chunks work efficiently

**Technical Notes:**
- Review all SKILL.md files for verbosity
- Use claude-haiku for simple tasks where possible
- Implement smart context loading (only load what's needed)
- Regular consolidation of progress.txt into AGENTS.md

**Dependencies:**
- Depends on: US-006c (apply updates to skills)

---

### US-014: Create End-to-End Test Project
**Priority:** High | **Complexity:** Medium

**User Story:**
As a template maintainer, I want an end-to-end test that validates the full workflow, so that I know the template works before using it for real projects.

**Acceptance Criteria:**
- [ ] Test project in tests/ directory
- [ ] Runs through all 6 phases automatically
- [ ] Validates output files are created correctly
- [ ] Tests at least one tech stack (Node.js or Python)
- [ ] Can be run with `./run-tests.sh`
- [ ] Documents test coverage and limitations

**Technical Notes:**
- Mock user inputs where needed
- Validate file existence and basic content
- Test workflow state transitions
- Don't require actual Claude API calls (or use small prompts)

**Dependencies:**
- Depends on: US-007, US-008 (tech stack and quality checks)

---

### US-015: GitHub Workflow Integration
**Priority:** Low | **Complexity:** Simple

**User Story:**
As a developer, I want basic GitHub workflow tips in the template, so that I can effectively use version control with my projects.

**Acceptance Criteria:**
- [ ] .gitignore includes common files (.workflow-state, temp files, etc.)
- [ ] Documentation explains basic git workflow (commit, push, branches)
- [ ] Commit message templates in .gitmessage
- [ ] Example GitHub commands in docs
- [ ] No automated GitHub Actions (out of scope for v1)

**Technical Notes:**
- Keep it simple - just documentation and config
- .gitignore should cover all temporary workflow files
- .gitmessage can guide consistent commit formatting

**Dependencies:**
- None

---

### US-016: Add Progress Consolidation Tool
**Priority:** Medium | **Complexity:** Medium

**User Story:**
As a developer using the template over time, I want progress.txt to stay manageable, so that it doesn't become too large and consume excessive tokens.

**Acceptance Criteria:**
- [ ] Script or command to consolidate progress.txt
- [ ] Extracts reusable patterns and moves to AGENTS.md or skills
- [ ] Archives old entries to progress-archive.txt
- [ ] Prompts user to review before consolidation
- [ ] Runs automatically when progress.txt exceeds size threshold
- [ ] Documentation explains consolidation process

**Technical Notes:**
- Could be manual script or automatic trigger
- Use Claudeception skill for pattern extraction
- Threshold: 10,000 lines or 50KB
- Keep recent entries in progress.txt for context

**Dependencies:**
- Depends on: US-002 (Claudeception integration)
- Depends on: US-006 (self-updating mechanism)

---

### US-017: Improve Phase Transition Experience
**Priority:** Low | **Complexity:** Simple

**User Story:**
As a developer going through the workflow, I want smooth transitions between phases, so that I know what to do next without confusion.

**Acceptance Criteria:**
- [ ] Each phase script ends with clear "next steps" message
- [ ] Phase completion validation before moving forward
- [ ] Helpful error messages when prerequisites are missing
- [ ] Option to review phase output before marking complete
- [ ] Confirmation before overwriting existing files

**Technical Notes:**
- Already partially implemented in phase scripts
- Add validation checks for required output files
- Consider adding `--dry-run` mode to preview changes

**Dependencies:**
- None

---

### US-018: Verify and Document Ralph Autonomous Build Loop
**Priority:** High | **Complexity:** Medium

**User Story:**
As a developer, I want the Ralph autonomous build loop verified and documented, so that I understand how phase 6 works and can trust it to build my projects reliably.

**Acceptance Criteria:**
- [ ] Test the existing Ralph build system with a sample project
- [ ] Verify it correctly reads prd.json and implements stories iteratively
- [ ] Verify it runs quality checks and only commits when passing
- [ ] Verify it updates progress.txt with learnings
- [ ] Verify it handles failures gracefully (retry, skip, or stop)
- [ ] Document how Ralph works in WORKFLOW.md or dedicated RALPH.md
- [ ] Document common issues and troubleshooting
- [ ] Create example prd.json that demonstrates a complete build

**Technical Notes:**
- Ralph is mentioned as "already implemented" - need to verify this
- Should follow the autonomous agent workflow from CLAUDE.md
- Key behaviors: pick story, implement, test, commit, update docs, repeat
- Must respect quality gates (typecheck, lint, test)
- Integration with Claudeception for learning capture

**Dependencies:**
- Depends on: US-008 (quality checks configuration)

---

### US-019: Create Skill Testing Framework
**Priority:** Medium | **Complexity:** Medium

**User Story:**
As a template maintainer, I want a framework to test individual skills, so that I can ensure each skill works correctly before using it in projects.

**Acceptance Criteria:**
- [ ] Create `test-skills.sh` script that tests all skills in skills/ directory
- [ ] Validates SKILL.md files exist and are properly formatted
- [ ] Tests that skills can be loaded by Claude Code's Skill tool
- [ ] Runs basic functionality tests for each skill (if applicable)
- [ ] Reports which skills pass/fail with clear error messages
- [ ] Documentation explains how to add tests for new skills
- [ ] Can run tests for specific skills: `./test-skills.sh claudeception`

**Technical Notes:**
- Tests could include:
  - File existence checks (SKILL.md, any required support files)
  - Markdown validation (proper formatting, required sections)
  - Skill invocation tests (can Claude Code load it?)
  - Output validation (for skills with predictable outputs)
- Use simple bash tests or a lightweight testing framework
- Mock Claude API calls where possible to avoid costs
- Tests should be fast (<30 seconds total)

**Dependencies:**
- Depends on: US-002, US-003, US-004, US-005 (skills integrated)

---

## Edge Case Stories

The following user stories address edge cases identified across 7 categories:
1. Data Validation & Input
2. Network & API Errors
3. State & Race Conditions
4. Empty States & No Data
5. Boundary Conditions & Limits
6. Third-Party & External Dependencies
7. Error Recovery & Resilience

---

### US-020: Handle Invalid or Corrupted State Files
**Priority:** High | **Complexity:** Simple
**Category:** Data Validation & Input, State & Race Conditions

**User Story:**
As a developer, I want the workflow to handle corrupted or invalid state files gracefully, so that I can recover from errors without losing all progress.

**Acceptance Criteria:**
- [ ] Workflow detects invalid .workflow-state file (non-numeric, out of range)
- [ ] Workflow detects corrupted .template-config file (invalid JSON or format)
- [ ] Invalid files trigger clear error messages explaining the issue
- [ ] User is prompted to reset or fix the state
- [ ] Option to restore from backup if available
- [ ] Workflow doesn't crash on file read errors

**Technical Notes:**
- Validate .workflow-state is 0-6 before using
- Validate .template-config is valid JSON with expected keys
- Provide option: "Reset to phase X" or "Fix manually"
- Consider automatic backups of state files before modification

**Dependencies:**
- Related to: US-010 (Workflow state management)

---

### US-021: Handle Network and External Resource Failures
**Priority:** High | **Complexity:** Medium
**Category:** Network & API Errors, Third-Party & External Dependencies

**User Story:**
As a developer, I want the template to handle network failures and unavailable resources gracefully, so that I can work offline or when external services are down.

**Acceptance Criteria:**
- [ ] Skill integration (US-002, US-003, US-004) handles GitHub repository unavailability
- [ ] Clear error message when skill sources can't be fetched
- [ ] Option to retry, skip, or provide local path for skills
- [ ] React best practices (US-005) handles Vercel guide being unavailable
- [ ] Fallback to cached or local copy if available
- [ ] Documentation explains how to work offline

**Technical Notes:**
- Check network connectivity before attempting downloads
- Implement retry logic with exponential backoff
- Cache fetched resources locally when possible
- Provide manual installation instructions in docs

**Dependencies:**
- Related to: US-002, US-003, US-004, US-005

---

### US-022: Handle Claude API Rate Limits and Failures
**Priority:** High | **Complexity:** Medium
**Category:** Network & API Errors, Boundary Conditions & Limits

**User Story:**
As a developer, I want the autonomous build loop to handle API rate limits and failures gracefully, so that my build doesn't fail permanently when the API is temporarily unavailable.

**Acceptance Criteria:**
- [ ] Build loop detects API rate limit errors (429 status)
- [ ] Implements exponential backoff retry strategy
- [ ] Pauses and notifies user when rate limited
- [ ] Saves progress before retrying
- [ ] Handles API failures (500 errors, timeouts) with retry
- [ ] Maximum retry attempts configurable (default: 3)
- [ ] Clear error messages distinguish between rate limits, failures, and other errors

**Technical Notes:**
- Parse error responses from Claude API
- Implement retry with delays: 10s, 30s, 60s
- Save current story state before each API call
- Allow user to abort or continue after failures
- Log all API errors to help with debugging

**Dependencies:**
- Related to: US-018 (Ralph build loop)
- Related to: US-013 (Token efficiency)

---

### US-023: Handle Concurrent Workflow Processes
**Priority:** Medium | **Complexity:** Medium
**Category:** State & Race Conditions

**User Story:**
As a developer, I want to be prevented from running multiple workflow instances simultaneously, so that state files don't get corrupted by concurrent writes.

**Acceptance Criteria:**
- [ ] Workflow creates a lock file (.workflow.lock) when starting
- [ ] Detects existing lock file and warns user
- [ ] Shows PID of process holding the lock
- [ ] Offers to remove stale locks (process no longer running)
- [ ] Lock is automatically removed on clean exit
- [ ] Lock removal on crash or Ctrl+C (trap cleanup)

**Technical Notes:**
- Lock file contains: PID, timestamp, current phase
- Check if PID exists before treating lock as active
- Use `trap` to cleanup lock on EXIT, INT, TERM signals
- Timeout stale locks after configurable period (default: 1 hour)

**Dependencies:**
- Related to: US-010 (Workflow state management)

---

### US-024: Handle Empty or Missing Required Files
**Priority:** High | **Complexity:** Simple
**Category:** Empty States & No Data

**User Story:**
As a developer, I want clear error messages when required files are missing, so that I know what to create or fix.

**Acceptance Criteria:**
- [ ] Phase 2 validates interview notes exist before generating PRD
- [ ] Phase 3 validates PRD exists before architecture planning
- [ ] Phase 4 validates PRD exists before edge case analysis
- [ ] Phase 6 validates prd.json exists before build
- [ ] Build loop handles empty user story list (no stories to build)
- [ ] Each validation provides clear, actionable error message
- [ ] Suggests previous phase to run if file is missing

**Technical Notes:**
- Check for file existence at phase start
- Check file is non-empty (size > 0)
- For JSON files, validate basic structure
- Error messages: "Missing tasks/prd.md. Run Phase 2 first: ./phases/2-generate-prd.sh"

**Dependencies:**
- None

---

### US-025: Handle Quality Check Failures and Infinite Loops
**Priority:** High | **Complexity:** Medium
**Category:** Error Recovery & Resilience, Boundary Conditions & Limits

**User Story:**
As a developer, I want the build loop to handle quality check failures intelligently, so that I don't get stuck in an infinite loop of failed checks.

**Acceptance Criteria:**
- [ ] Build loop tracks number of consecutive quality check failures
- [ ] After N failures (default: 3), prompts user for action
- [ ] User options: retry, skip story, skip checks, abort build
- [ ] Failed checks show full error output for debugging
- [ ] Option to run individual check for testing: `npm run typecheck`
- [ ] Documentation explains how to fix common quality check issues

**Technical Notes:**
- Counter resets on successful check
- Store failure count in build state
- Timeout for individual checks (default: 5 minutes)
- Kill hung processes and report timeout
- Log all check output to build.log for troubleshooting

**Dependencies:**
- Related to: US-008 (Quality checks configuration)
- Related to: US-018 (Ralph build loop)

---

### US-026: Handle Disk Space and Resource Limits
**Priority:** Medium | **Complexity:** Simple
**Category:** Boundary Conditions & Limits

**User Story:**
As a developer, I want to be warned when disk space is low, so that the build doesn't fail halfway through due to full disk.

**Acceptance Criteria:**
- [ ] Check available disk space before starting build phase
- [ ] Warn if less than 100MB free
- [ ] Error if less than 50MB free
- [ ] Check progress.txt size before appending
- [ ] Warn if progress.txt exceeds 1MB
- [ ] Suggest consolidation when limits approached

**Technical Notes:**
- Use `df` command to check disk space
- Check file sizes with `wc -c` or `stat`
- Warnings should be clear but not blocking
- Hard errors prevent data corruption

**Dependencies:**
- Related to: US-016 (Progress consolidation)

---

### US-027: Handle Missing or Broken Dependencies
**Priority:** High | **Complexity:** Medium
**Category:** Third-Party & External Dependencies

**User Story:**
As a developer, I want to be notified of missing dependencies early, so that I can install them before the workflow fails.

**Acceptance Criteria:**
- [ ] one-time-setup.sh checks for required tools: git, jq, Claude Code
- [ ] Workflow phases check for their specific dependencies
- [ ] Agent-browser skill checks for browser drivers
- [ ] Quality checks verify tools exist before running (npm, pytest, etc.)
- [ ] Clear installation instructions for each missing dependency
- [ ] Option to skip dependency checks (at user's risk)

**Technical Notes:**
- Use `command -v` to check for executables
- Version checks where important (e.g., Bash version)
- Provide OS-specific installation commands:
  - macOS: `brew install jq`
  - Linux: `apt-get install jq` or `yum install jq`
- Store dependency check results to avoid repeated checks

**Dependencies:**
- Related to: US-003 (Agent-browser skill)
- Related to: US-008 (Quality checks)

---

### US-028: Handle Malformed or Invalid PRD/JSON Files
**Priority:** High | **Complexity:** Medium
**Category:** Data Validation & Input

**User Story:**
As a developer, I want validation of PRD and JSON files before processing, so that malformed data doesn't cause cryptic errors during the build.

**Acceptance Criteria:**
- [ ] Validate prd.json is valid JSON before build
- [ ] Check required fields exist: userStories, qualityChecks, etc.
- [ ] Validate user story structure: id, description, acceptanceCriteria, passes
- [ ] Detect circular dependencies in stories
- [ ] Validate quality check commands are non-empty strings
- [ ] Clear error messages point to specific validation failures
- [ ] Option to lint/validate prd.json: `./validate-prd.sh`

**Technical Notes:**
- Use `jq` for JSON validation
- JSON schema validation if available
- Check for common issues:
  - Missing required fields
  - Wrong data types
  - Empty arrays where data expected
- Suggest fixes in error messages

**Dependencies:**
- Related to: US-018 (Ralph build loop)

---

### US-029: Handle Progress File Corruption and Recovery
**Priority:** Medium | **Complexity:** Medium
**Category:** Data Validation & Input, Error Recovery & Resilience

**User Story:**
As a developer, I want to recover from progress.txt corruption, so that I don't lose all learnings from previous iterations.

**Acceptance Criteria:**
- [ ] Backup progress.txt before each modification
- [ ] Detect corrupted progress.txt (invalid format, encoding issues)
- [ ] Option to restore from most recent backup
- [ ] Keep last 5 backups with timestamps
- [ ] Validate markdown format before accepting entries
- [ ] Recovery mode to manually edit and validate progress.txt

**Technical Notes:**
- Backup to progress.txt.backup.TIMESTAMP
- Validate UTF-8 encoding
- Check for basic markdown structure
- Automated cleanup of old backups (keep 5 most recent)
- Validation script: `./validate-progress.sh`

**Dependencies:**
- Related to: US-006a (Capture learnings)
- Related to: US-016 (Progress consolidation)

---

### US-030: Handle Empty Build Scenarios
**Priority:** Medium | **Complexity:** Simple
**Category:** Empty States & No Data

**User Story:**
As a developer, I want graceful handling when there's nothing to build, so that the workflow completes successfully even with no work to do.

**Acceptance Criteria:**
- [ ] Build loop detects when all stories have passes: true
- [ ] Shows success message: "All stories complete!"
- [ ] Generates final summary report
- [ ] Offers to consolidate progress.txt
- [ ] Exits cleanly with success status
- [ ] Documents that empty builds are valid scenarios

**Technical Notes:**
- Check all stories before starting loop
- Success case should be clear and positive
- Generate summary: total stories, time spent, etc.
- Optionally tag/commit completion milestone

**Dependencies:**
- Related to: US-018 (Ralph build loop)

---

## Technical Requirements

### Quality Checks

Quality checks will be configured based on selected tech stack:

**Node.js/TypeScript:**
```bash
npm run typecheck  # Type checking with tsc
npm run lint       # ESLint
npm run test       # Jest or Vitest
npm run build      # Production build validation
```

**Python:**
```bash
mypy .            # Type checking
pylint .          # Linting
pytest            # Testing
```

**React/Next.js:**
```bash
npm run typecheck  # TypeScript checking
npm run lint       # ESLint with React rules
npm test           # Jest with React Testing Library
npm run build      # Production build
```

**Agnostic:**
User-defined or generic checks (file structure validation, documentation checks)

### Tech Stack

**Current Implementation:**
- Shell scripts (Bash 3.2+ compatible)
- Git for version control
- jq for JSON processing
- Claude Code CLI for AI capabilities

**Future Considerations:**
- Support for multiple languages/frameworks
- Plugin system for tech-specific tooling

### Non-Functional Requirements

**Performance:**
- Workflow phases complete in under 30 seconds each (excluding AI processing)
- Minimal disk space usage (<10MB for template itself)
- Fast startup time (<1 second for workflow.sh)

**Security:**
- No secrets in committed files
- .gitignore properly configured
- No execution of untrusted code
- User approval for file modifications

**Scalability:**
- Template works for small and large projects
- Progress.txt consolidation prevents unbounded growth
- Skills remain modular and independent

**Accessibility:**
- Clear, readable terminal output
- Color-blind friendly indicators (not just color-based)
- Works in screen readers
- Simple, intuitive commands

**Compatibility:**
- macOS (primary) with Bash 3.2+
- Linux (secondary) with Bash 4+
- Windows via WSL (untested but should work)

---

## Out of Scope

### Not Building in v1

- GUI/web interface for the workflow
- IDE-specific plugins or extensions
- Multi-user/team collaboration features
- Billing or payment tracking
- Real-time collaboration tools
- Automatic dependency updates
- Package manager integration beyond basics

### Future Work (Post v1)

**CI/CD Automation:**
- GitHub Actions workflows
- Automated testing on pull requests
- Continuous deployment pipelines

**Cloud Deployment:**
- One-click deployment to Vercel, AWS, etc.
- Infrastructure as code templates
- Environment configuration management

**Enhanced Features:**
- Visual workflow progress dashboard
- Multi-language UI (internationalization)
- Template marketplace for sharing skills
- Analytics and usage tracking
- Integration with project management tools (Jira, Linear, etc.)

---

## Assumptions & Constraints

### Assumptions

1. Users have Claude Code CLI installed and configured
2. Users have basic development tools: git, bash, text editor
3. Projects will follow some structure (code, docs, or research-based)
4. Users are comfortable with command-line interfaces
5. Internet connection available for API calls
6. Users understand basic project management concepts

### Constraints

**Budget:**
- Minimize API token consumption
- Efficient context management
- Use claude-haiku for simple tasks where appropriate

**Timeline:**
- No hard deadline, but v1 should be usable soon
- Focus on core features first, enhancements later

**Technical:**
- Must run locally without cloud dependencies
- Bash 3.2+ compatibility required (macOS)
- Minimal external dependencies (git, jq, Claude Code)
- No platform-specific features that break cross-platform use

**Scope:**
- Framework-agnostic by design
- Must work for both code and non-code projects
- Self-contained template (no external services required)

---

## Appendix

### Glossary

- **Autonomous Build Loop:** Phase 6 system where Claude iteratively builds the product story by story
- **Claudeception:** Continuous learning system that extracts reusable knowledge from sessions
- **PRD:** Product Requirements Document - detailed specifications with user stories
- **User Story:** Functional requirement written from user perspective with acceptance criteria
- **Quality Checks:** Automated tests (typecheck, lint, test) that must pass before committing
- **Tech Stack:** The programming language, framework, and tools used for a project
- **Workflow Phase:** One of six stages in the development process (discovery → build)

### References

- [Discovery Interview Notes](tasks/interview-notes.md)
- [Architecture Document](tasks/architecture.md) - TBD
- [Claudeception](https://github.com/blader/Claudeception)
- [Agent Browser Skill](https://github.com/rohunj/claude-build-workflow/tree/main/skills/agent-browser)
- [Compound Engineering Skill](https://github.com/rohunj/claude-build-workflow/tree/main/skills/compound-engineering)
- [React Best Practices](https://vercel.com/blog/introducing-react-best-practices)

### Story Summary

**Total Stories:** 32 (21 original + 11 edge cases)

**By Priority:**
- High: 20 stories (12 original + 8 edge cases)
- Medium: 10 stories (7 original + 3 edge cases)
- Low: 2 stories

**By Complexity:**
- Simple: 9 stories (5 original + 4 edge cases)
- Medium: 21 stories (14 original + 7 edge cases)
- Complex: 2 stories

**By Category:**
- Original Feature Stories: 21
- Edge Case Stories: 11
  - Data Validation & Input: 3 stories (US-020, US-028, US-029)
  - Network & API Errors: 2 stories (US-021, US-022)
  - State & Race Conditions: 2 stories (US-020, US-023)
  - Empty States & No Data: 2 stories (US-024, US-030)
  - Boundary Conditions & Limits: 2 stories (US-022, US-026)
  - Third-Party & External Dependencies: 2 stories (US-021, US-027)
  - Error Recovery & Resilience: 3 stories (US-022, US-025, US-029)

**Current Status:**
- Complete: 1 (US-001)
- In Progress: 0
- Not Started: 31

### Estimated Timeline

Based on complexity estimates:
- Simple stories (9): ~0.5-1 hour each = ~4.5-9 hours
- Medium stories (21): ~1-3 hours each = ~21-63 hours
- Complex stories (2): ~3-6 hours each = ~6-12 hours

**By Priority:**
- High priority (20 stories): ~31-62 hours
- Medium priority (10 stories): ~15-30 hours
- Low priority (2 stories): ~2-6 hours

**Total:** ~48-98 hours of development work for v1 (includes edge case handling)
**Original estimate:** ~42-63 hours (without edge cases)
**Edge case overhead:** ~6-35 hours (11 stories)

---

## Next Steps

1. ✅ Review and approve this PRD
2. ✅ Proceed to **Phase 3: Architecture Planning** to define technical approach
3. ✅ Complete **Phase 4: Edge Case Analysis** to identify edge cases
4. **NEXT:** Run **Phase 5: Story Quality Validation** to ensure stories are build-ready
5. **THEN:** Begin **Phase 6: Autonomous Build** to implement the stories

---

**Generated:** 2026-01-20
**Last Updated:** 2026-01-21 (Phase 4: Edge Cases Added)
**Version:** 1.1 Ready for Build
