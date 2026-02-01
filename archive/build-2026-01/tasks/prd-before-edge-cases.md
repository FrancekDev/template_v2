# Product Requirements Document

## Product Overview

**Product Name:** Universal Project Template with Autonomous Workflow
**Version:** 1.0
**Date:** 2026-01-20
**Status:** Draft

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

**Total Stories:** 21

**By Priority:**
- High: 12 stories
- Medium: 7 stories
- Low: 2 stories

**By Complexity:**
- Simple: 5 stories
- Medium: 14 stories
- Complex: 2 stories

**Current Status:**
- Complete: 1 (US-001)
- In Progress: 0
- Not Started: 20

### Estimated Timeline

Based on 1-3 hours per story (Medium complexity):
- High priority: ~24-36 hours
- Medium priority: ~14-21 hours
- Low priority: ~4-6 hours

**Total:** ~42-63 hours of development work for v1

---

## Next Steps

1. Review and approve this PRD
2. Proceed to **Phase 3: Architecture Planning** to define technical approach
3. Complete **Phase 4: Edge Case Analysis** to identify edge cases
4. Run **Phase 5: Story Quality Validation** to ensure stories are build-ready
5. Begin **Phase 6: Autonomous Build** to implement the stories

---

**Generated:** 2026-01-20
**Last Updated:** 2026-01-20
**Version:** 1.0 Draft
