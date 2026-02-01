# Discovery Interview Notes

**Date:** 2026-01-20
**Project:** Universal Project Template with Autonomous Workflow System

## Problem & Solution

**Problem:**
Starting new projects is too time-consuming due to repetitive setup work. Every new project requires manually configuring workflows, adding skills, setting up agents, organizing repo structure, and implementing best practices from scratch.

**Solution:**
A lightweight, simple, and flexible project template that serves as a "whiteboard" for spinning up new projects quickly. The template comes pre-configured with:
- Complete 6-phase autonomous workflow system (discovery → PRD → architecture → edge cases → validation → build)
- Pre-loaded skills and agents
- Clean repository structure
- Self-updating mechanism that improves skills and documentation based on learnings from each project iteration

**Core Value Proposition:**
Clone → Run workflow → Start coding in under 5 minutes, with everything already optimized and following best practices.

## Target Users

**Primary User:**
- Mid-experienced developers who start new projects frequently
- May not be CLI/git experts, so the system must be simple and user-friendly
- Need a fast, efficient way to bootstrap projects without repetitive setup

**Secondary Users:**
- Other developers who want a battle-tested template with autonomous workflow capabilities

**User Goals:**
- Clone the template for a new project
- Run the discovery interview to define requirements
- Let the autonomous system handle the heavy lifting
- Focus on building, not configuring

**Pain Points:**
- Too much time spent on project setup
- Inconsistent practices across projects
- Having to manually add skills, agents, and workflow tooling to each new project
- Needing to remember and implement best practices every time

## Core Features

### Must Have

**1. Bug-Free 6-Phase Workflow System**
- Phase 1: Discovery Interview
- Phase 2: Generate PRD
- Phase 3: Architecture Planning
- Phase 4: Edge Case Analysis
- Phase 5: Story Quality Validation
- Phase 6: Autonomous Build Loop

**2. Pre-Configured Skills**
- Claudeception (https://github.com/blader/Claudeception) - continuous learning that extracts reusable knowledge
- Agent-browser (https://github.com/rohunj/claude-build-workflow/tree/main/skills/agent-browser) - browser automation
- Compound-engineering (https://github.com/rohunj/claude-build-workflow/tree/main/skills/compound-engineering) - complex engineering tasks
- React best practices integration (https://vercel.com/blog/introducing-react-best-practices)

**3. Language/Framework Selection**
- During initial setup, prompt user to select tech stack
- Configure quality checks, file structure, and best practices accordingly
- Support for common stacks out of the box

**4. Self-Updating Mechanism**
- Template learns from each project iteration
- Automatically updates its own skills and documentation based on learnings
- Similar to Claudeception but for the template itself

**5. Clean Repository Structure**
- Organized directories: skills/, phases/, tasks/
- Clear documentation (WORKFLOW.md, CLAUDE.md, AGENTS.md files)
- Easy to understand and navigate

**6. Compatibility**
- Works on macOS with Bash 3.2+
- Minimal dependencies (git, jq, Claude Code CLI)

### Nice to Have

**1. Multi-Language/Framework Support**
- Pre-built configurations for:
  - Node.js/TypeScript
  - Python
  - React/Next.js
  - Go, Rust, etc.

**2. Project Type Flexibility**
- Support for code projects (apps, APIs, CLIs)
- Support for non-code projects (documentation, research, content creation, data analysis)

**3. Enhanced Skill Library**
- Growing collection of proven skills that work across projects
- Community-contributed skills

### Future Work (Post v1)

**1. CI/CD Automation**
- Automated testing pipelines
- GitHub Actions integration
- Continuous deployment workflows

**2. Cloud Deployment**
- One-click deployment to cloud platforms (Vercel, AWS, etc.)
- Infrastructure as code templates
- Environment management

### Integrations

**GitHub:**
- Basic git operations (commit, push, pull)
- No complex automation or GitHub Actions required
- Simple, straightforward version control

## Success Metrics

**Primary Metrics:**

1. **Time to Start Coding:** Clone → workflow → coding in under 5 minutes
2. **Self-Improvement Rate:** Skills and documentation improve with each project iteration
3. **Maintenance Burden:** Rarely need to manually fix or update the template
4. **Setup Time Saved:** Significant reduction compared to manual project setup

**Performance Requirements:**

1. **Speed:** Fast execution, no waiting
2. **Resource Efficiency:** Minimal token and context consumption to reduce API costs
3. **Reliability:** Bug-free workflow execution on macOS (Bash 3.2+)

**Definition of "Done" for v1:**
- Can clone the template
- Run workflow.sh successfully
- Complete discovery interview
- Generate working PRD, architecture, and build plan
- Spin up a new project easily without manual configuration
- Template is self-sufficient and requires minimal intervention

## Scope & Boundaries

### In Scope

- 6-phase autonomous workflow system
- Pre-configured skills (Claudeception, agent-browser, compound-engineering, React best practices)
- Language/framework selection during setup
- Self-updating skills and documentation
- Support for code AND non-code projects
- Basic git integration
- Clean, organized repository structure
- macOS compatibility (Bash 3.2+)

### Out of Scope (Not Building)

- GUI/web interface for the workflow
- IDE-specific integrations
- Multi-user/team collaboration features
- Billing/payment tracking
- Real-time collaboration tools

### Constraints

**Budget:**
- Must be budget-conscious with API usage
- Minimize token consumption
- Minimize context usage
- Efficient API calls only when necessary

**Timeline:**
- No specific deadline, but v1 should be usable soon

**Infrastructure:**
- Must run locally
- No cloud dependencies required
- Simple setup with minimal external services

### Assumptions

**Required:**
- User has Claude Code CLI installed and configured
- User has basic development tools (git, bash, text editor)

**Nice to Have (but not required):**
- User knows git/CLI basics (but keep it simple enough for those who don't)
- Projects will follow some structure (code or documentation-based)

**Flexibility:**
- Template should work for various project types (code, docs, research, data analysis)
- Users may have different technical levels

## Additional Notes

**Current Status:**
- Basic workflow system implemented (workflow.sh, phases/, skills/)
- Recently fixed Bash 3.2 compatibility issue (associative arrays → functions)
- Directory structure in place

**Technical Details:**
- workflow.sh orchestrates the 6 phases
- Each phase has its own script in phases/ directory
- Skills are modular in skills/ directory
- State tracking via .workflow-state file

**Key Insights:**
- The template itself is a meta-project that improves over time
- Should follow its own workflow (eat your own dog food)
- Simplicity and speed are more important than feature completeness
- Self-updating is a core differentiator

**Next Steps:**
1. Integrate Claudeception skill
2. Add agent-browser skill
3. Add compound-engineering skill
4. Implement language/framework selection in workflow
5. Create self-updating mechanism
6. Test with a real project from start to finish
