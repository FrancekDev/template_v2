# Architecture Plan

## Executive Summary

The Universal Project Template is a **meta-project**: a self-contained repository structure that serves as a starting point for new projects. It consists of Node.js scripts for workflow orchestration, modular skill definitions, and a self-updating learning system. The architecture prioritizes simplicity, cross-platform compatibility, minimal dependencies, and framework-agnostic design to work across different project types (code, documentation, research).

---

## Tech Stack

### Core Technologies

**Runtime:** Node.js 18+ (LTS)
**Reasoning:**
- Cross-platform (macOS, Linux, Windows)
- Rich ecosystem and built-in modules (fs, path, child_process)
- Native JSON support (no external parser needed)
- Better string manipulation and async handling than bash
- TypeScript support for type safety (optional)
- Familiar to most developers

**Version Control:** Git
**Reasoning:** Industry standard, required for tracking project changes and learnings over time.

**AI Integration:** Claude Code CLI
**Reasoning:** Required for autonomous build loop, skill execution, and self-updating mechanism.

**Package Manager:** npm (comes with Node.js)
**Reasoning:**
- Standard Node.js package manager
- Handles dependencies
- Scripts for quality checks (npm run test, etc.)

### No Traditional Frontend/Backend

This template **does not have** a traditional web frontend or backend. It's a **development workflow system** that orchestrates Claude Code to build other projects.

### Configuration Management

**File:** `.template-config.json`
**Format:** JSON
**Contents:**
- `tech_stack`: Selected technology (Node.js, Python, React, etc.)
- `quality_checks`: Commands for typecheck, lint, test, build
- `project_type`: code, documentation, research, data-analysis
- `version`: Template version for upgrade tracking

**Example:**
```json
{
  "tech_stack": "nodejs",
  "project_type": "code",
  "quality_checks": {
    "typecheck": "npm run typecheck",
    "lint": "npm run lint",
    "test": "npm test",
    "build": "npm run build"
  },
  "template_version": "1.0.0"
}
```

**File:** `.workflow-state`
**Format:** Single integer (0-6)
**Contents:** Current phase number for workflow resumption

**File:** `package.json`
**Purpose:** Node.js project configuration and scripts

**Example:**
```json
{
  "name": "universal-project-template",
  "version": "1.0.0",
  "description": "Self-improving project template with autonomous workflow",
  "main": "workflow.js",
  "scripts": {
    "setup": "node setup.js",
    "workflow": "node workflow.js",
    "test": "node tests/run-all-tests.js",
    "test:skills": "node tests/test-skills.js",
    "test:workflow": "node tests/test-workflow.js",
    "review-learnings": "node lib/review-learnings.js",
    "consolidate": "node lib/consolidate-learnings.js"
  },
  "engines": {
    "node": ">=18.0.0"
  },
  "dependencies": {},
  "devDependencies": {},
  "keywords": ["template", "workflow", "claude", "automation"],
  "author": "",
  "license": "MIT"
}
```

---

## Repository Structure

```
template_v2/
├── .claude/                    # Claude Code configuration
├── .git/                       # Git repository
├── .gitignore                  # Ignore temp files, state, etc.
├── .template-config.json.json       # User's tech stack and preferences
├── .workflow-state             # Current workflow phase (0-6)
├── package.json                # Node.js dependencies and scripts
├── README.md                   # Entry point for new users
├── WORKFLOW.md                 # Detailed workflow documentation
├── CLAUDE.md                   # Instructions for autonomous agent
├── setup.js                    # Initialize project structure
├── workflow.js                 # Main workflow orchestrator
├── lib/                        # Shared utilities
│   ├── config.js               # Config file management
│   ├── state.js                # Workflow state management
│   ├── ralph.js                # Autonomous build loop
│   └── utils.js                # Shared utility functions
├── phases/                     # Phase scripts
│   ├── 1-discover.js           # Discovery interview
│   ├── 2-generate-prd.js       # PRD generation
│   ├── 3-architecture.js       # Architecture planning
│   ├── 4-edge-cases.js         # Edge case analysis
│   ├── 5-validate.js           # Story quality validation
│   └── 6-build.js              # Autonomous build orchestrator (calls ralph.js)
├── skills/                     # Modular skill definitions
│   ├── README.md               # Skill catalog
│   ├── interview/
│   │   └── SKILL.md            # Discovery interview skill
│   ├── prd/
│   │   └── SKILL.md            # PRD generation skill
│   ├── architecture/
│   │   └── SKILL.md            # Architecture planning skill
│   ├── edge-cases/
│   │   └── SKILL.md            # Edge case analysis skill
│   ├── story-quality/
│   │   └── SKILL.md            # Story validation skill
│   ├── claudeception/          # Continuous learning
│   │   └── SKILL.md
│   ├── agent-browser/          # Browser automation
│   │   └── SKILL.md
│   ├── compound-engineering/   # Complex engineering tasks
│   │   └── SKILL.md
│   └── react-best-practices/   # React patterns
│       └── SKILL.md
├── tasks/                      # Workflow outputs
│   ├── interview-notes.md      # Phase 1 output
│   ├── prd.md                  # Phase 2 output
│   ├── architecture.md         # Phase 3 output
│   ├── story-quality-report.md # Phase 5 output
│   └── prd.json                # Phase 6 input (generated from prd.md)
├── tests/                      # Testing infrastructure
│   ├── test-skills.js          # Skill validation tests
│   ├── test-workflow.js        # End-to-end workflow tests
│   └── fixtures/               # Test data and mocks
├── progress.txt                # Learning capture (appended during builds)
├── progress-archive.txt        # Archived old learnings
└── [PROJECT FILES]             # User's actual project files created during phase 6
```

---

## Workflow Architecture

### Phase Flow

```
Phase 0: Setup
    └─> Initialize directories, check prerequisites
         Output: Repository structure ready

Phase 1: Discovery Interview
    └─> Interactive Q&A with user
         Output: tasks/interview-notes.md

Phase 2: Generate PRD
    └─> Transform interview notes into user stories
         Output: tasks/prd.md

Phase 3: Architecture Planning
    └─> Design tech stack and system architecture
         Output: tasks/architecture.md

Phase 4: Edge Case Analysis
    └─> Identify edge cases across 7 categories
         Output: Updated tasks/prd.md with edge cases

Phase 5: Story Quality Validation
    └─> Validate stories are ready for autonomous build
         Output: tasks/story-quality-report.md

Phase 6: Autonomous Build (Ralph)
    └─> Iteratively implement stories
         Loop: Pick story → Implement → Test → Commit → Update docs → Repeat
         Output: Working project + progress.txt learnings
```

### State Management

**State File:** `.workflow-state`
- Contains single integer: current phase number (0-6)
- Updated by `workflow.js` when phase completes
- Used for resumption and progress tracking
- Can be manually reset (delete file → starts from phase 0)

**State Management Module:** `lib/state.js`
- Provides functions: `getCurrentPhase()`, `setPhase(n)`, `resetState()`
- Handles file I/O and validation
- Used by all phase scripts

**Phase Completion Checks:**
- Each phase validates required output file exists
- User confirms completion before advancing
- Can skip phases (with warning) for power users

---

## Skill System Architecture

### Skill Definition Format

Each skill is a directory containing:
- `SKILL.md` - Markdown file with instructions for Claude Code
- Optional support files (examples, templates, test data)

**SKILL.md Structure:**
```markdown
# Skill Name

You are [role description]...

## Your Task
[What the skill does]

## Input
[What files/data the skill needs]

## Process
[Step-by-step instructions]

## Output Format
[Expected output structure]

## Quality Checklist
[Validation criteria]
```

### Skill Loading

Skills are loaded by Claude Code via the `Skill` tool:
```bash
claude code
> "Use the discovery interview skill in skills/interview/SKILL.md"
```

Or invoked directly in phase scripts:
```bash
cat skills/interview/SKILL.md
# Display prompt to user or pipe to Claude
```

### Skill Categories

1. **Workflow Skills** (part of 6-phase process)
   - interview, prd, architecture, edge-cases, story-quality

2. **Engineering Skills** (used during build phase)
   - compound-engineering, agent-browser

3. **Learning Skills** (continuous improvement)
   - claudeception

4. **Framework-Specific Skills** (tech stack dependent)
   - react-best-practices, python-best-practices (future)

---

## Self-Updating Architecture

### Learning Capture (US-006a)

**When:** After each story completion in phase 6
**What:** Captures insights in `progress.txt`
**Format:**
```markdown
## [STORY-ID] - Story Title
**Date**: YYYY-MM-DD HH:MM
**Status**: ✓ Complete

### What Was Done
- Implementation detail 1
- Implementation detail 2
- Files modified: list

### Learnings for Future Iterations
- Pattern: [reusable insight]
- Gotcha: [issue encountered and solution]
- Context: [useful background]
```

**How:** Claudeception skill extracts learnings and appends to progress.txt

### User Review and Approval (US-006b)

**Script:** `node lib/review-learnings.js`

**Process:**
1. Parses progress.txt for unapproved learnings
2. Identifies which SKILL.md or AGENTS.md files would be updated
3. Shows diff of proposed changes
4. Prompts user: Approve (y), Reject (n), Edit (e)
5. Marks learning as [APPROVED] or [REJECTED] in progress.txt

**Example Prompt:**
```
Learning: "API calls should use retry logic with exponential backoff"
Would update: skills/compound-engineering/SKILL.md

Proposed change:
+ ## Best Practices
+ - Use retry logic for API calls (exponential backoff, 3 attempts)

Approve this learning? (y/n/e):
```

### Apply Updates (US-006c)

**When:** After user approves learnings
**What:** Modifies SKILL.md and AGENTS.md files
**How:**
- Atomic updates (all or nothing)
- Creates backup: `.skill-backups/SKILL.md.TIMESTAMP`
- Uses git commit to track changes
- Logs updates to `.learning-updates.log`

**Safety:**
- Never overwrites without backup
- Rollback available: `git revert <commit>`
- User can manually edit before applying

### Consolidation (US-016)

**Trigger:** When progress.txt exceeds 50KB or 10,000 lines
**Process:**
1. Use Claudeception to extract reusable patterns
2. Update relevant AGENTS.md or SKILL.md files
3. Move old entries to progress-archive.txt
4. Keep recent 50 entries in progress.txt for context

**Script:** `node lib/consolidate-learnings.js`

---

## Tech Stack Selection Flow (US-007)

### When It Happens

**Option 1: During Phase 1 (Discovery)**
- Ask tech stack question as part of interview
- Store in .template-config.json immediately

**Option 2: Early Phase 2 (PRD Generation)**
- Prompt before generating PRD
- Informs PRD structure and quality checks

### Recommended: Phase 1 Integration

Add to discovery interview:
```markdown
### 6. Technical Foundation (NEW)

**Main Question:** What technology stack will you use for this project?

Options:
1. Node.js/TypeScript
2. Python
3. React/Next.js
4. Go
5. Documentation (Markdown, Hugo, etc.)
6. Research/Data Analysis
7. Other/Agnostic (I'll decide later)

**Follow-up:** What quality checks do you want? (default: typecheck, lint, test)
```

### Configuration Storage

`.template-config.json`:
```json
{
  "tech_stack": "nodejs",
  "project_type": "code",
  "quality_checks": {
    "typecheck": "npm run typecheck",
    "lint": "npm run lint",
    "test": "npm test",
    "build": "npm run build"
  },
  "template_version": "1.0.0"
}
```

### Quality Check Configuration (US-008)

**Node.js/TypeScript:**
```json
{
  "typecheck": "npm run typecheck",
  "lint": "npm run lint",
  "test": "npm test",
  "build": "npm run build"
}
```

**Python:**
```json
{
  "typecheck": "mypy .",
  "lint": "pylint .",
  "test": "pytest",
  "build": null
}
```

**Documentation:**
```json
{
  "typecheck": null,
  "lint": "markdownlint **/*.md",
  "test": "markdown-link-check **/*.md",
  "build": "hugo"
}
```

**Research/Data:**
```json
{
  "typecheck": null,
  "lint": "pylint *.py",
  "test": "pytest tests/",
  "build": "python generate_report.py"
}
```

---

## Ralph Autonomous Build System (US-018)

### Overview

Ralph is the autonomous agent loop in Phase 6 that iteratively implements user stories from prd.json.

### Architecture

**Input:** `tasks/prd.json` (converted from prd.md)
**Instructions:** `CLAUDE.md`
**Output:** Working project + progress.txt learnings

### Build Loop

**File:** `lib/ralph.js`

```javascript
// Ralph autonomous build loop
async function runBuildLoop() {
  const prd = loadPRD('tasks/prd.json');

  while (hasIncompleteStories(prd)) {
    // 1. Select highest priority story with passes: false
    const story = selectNextStory(prd);
    console.log(`Implementing ${story.id}: ${story.title}`);

    // 2. Implement the story via Claude Code
    await implementStory(story);

    // 3. Run quality checks
    const checksPass = await runQualityChecks();

    // 4. If checks fail, fix and retry
    if (!checksPass) {
      console.log('Quality checks failed, retrying...');
      continue;
    }

    // 5. Update progress.txt with learnings
    await captureLearnings(story);

    // 6. Commit changes
    await gitCommit(story);

    // 7. Mark story as passes: true in prd.json
    updatePRD(story.id, { passes: true });

    // 8. Check if all stories complete
    if (allStoriesComplete(prd)) {
      console.log('<promise>COMPLETE</promise>');
      process.exit(0);
    }
  }
}
```

### Quality Gates

**Before Commit:**
- Run all quality checks from .template-config.json
- All must pass (exit code 0)
- If any fail: fix issues, re-run checks, repeat

**Quality Check Execution:**
```javascript
// lib/quality-checks.js
const { execSync } = require('child_process');
const fs = require('fs');

function runQualityChecks() {
  const config = JSON.parse(fs.readFileSync('.template-config.json', 'utf8'));
  const checks = config.quality_checks;

  try {
    // Run each check if defined
    if (checks.typecheck) {
      console.log('Running typecheck...');
      execSync(checks.typecheck, { stdio: 'inherit' });
    }

    if (checks.lint) {
      console.log('Running lint...');
      execSync(checks.lint, { stdio: 'inherit' });
    }

    if (checks.test) {
      console.log('Running tests...');
      execSync(checks.test, { stdio: 'inherit' });
    }

    return true; // All checks passed
  } catch (error) {
    console.error('Quality checks failed:', error.message);
    return false;
  }
}
```

### Learning Capture Integration

After each story:
1. Claudeception skill extracts learnings
2. Append to progress.txt
3. Continue to next story

At end of build phase:
1. Prompt user to review learnings
2. User approves/rejects updates
3. Template self-updates based on approvals

---

## Testing Architecture

### Test Categories

#### 1. Skill Tests (US-019)

**Script:** `tests/test-skills.js`

**What It Tests:**
- SKILL.md files exist and are well-formed
- Required sections present (Task, Input, Process, Output)
- Markdown syntax valid
- Skills are loadable by Claude Code

**Example:**
```javascript
const fs = require('fs');
const path = require('path');

function testSkills() {
  const skillsDir = 'skills';
  const skillDirs = fs.readdirSync(skillsDir).filter(f =>
    fs.statSync(path.join(skillsDir, f)).isDirectory()
  );

  let passed = 0;
  let failed = 0;

  skillDirs.forEach(skillName => {
    const skillFile = path.join(skillsDir, skillName, 'SKILL.md');

    // Check file exists
    if (!fs.existsSync(skillFile)) {
      console.error(`FAIL: ${skillName} missing SKILL.md`);
      failed++;
      return;
    }

    // Check required sections
    const content = fs.readFileSync(skillFile, 'utf8');
    const requiredSections = ['## Your Task', '## Input', '## Process', '## Output'];

    for (const section of requiredSections) {
      if (!content.includes(section)) {
        console.error(`FAIL: ${skillName} missing ${section}`);
        failed++;
        return;
      }
    }

    console.log(`PASS: ${skillName}`);
    passed++;
  });

  console.log(`\nResults: ${passed} passed, ${failed} failed`);
  return failed === 0;
}

testSkills();
```

#### 2. Workflow Tests (US-014)

**Script:** `tests/test-workflow.js`

**What It Tests:**
- All 6 phases can run without errors
- Phase scripts produce expected output files
- State transitions work correctly
- Phase validation catches missing prerequisites

**Example Test Case:**
```javascript
const fs = require('fs');
const { execSync } = require('child_process');

function testPhaseTransition() {
  // Clean up
  if (fs.existsSync('.workflow-state')) fs.unlinkSync('.workflow-state');
  if (fs.existsSync('tasks/prd.md')) fs.unlinkSync('tasks/prd.md');

  // Create mock interview notes
  fs.copyFileSync('tests/fixtures/interview-notes.md', 'tasks/interview-notes.md');

  // Set state to phase 2
  fs.writeFileSync('.workflow-state', '2');

  // Run phase 2 (in test mode, mock user inputs)
  try {
    execSync('node phases/2-generate-prd.js --test', { stdio: 'inherit' });

    // Validate output
    if (!fs.existsSync('tasks/prd.md')) {
      throw new Error('PRD not generated');
    }

    const prdContent = fs.readFileSync('tasks/prd.md', 'utf8');
    if (!prdContent.includes('User Stories')) {
      throw new Error('PRD missing User Stories section');
    }

    console.log('PASS: Phase 1→2 transition');
    return true;
  } catch (error) {
    console.error('FAIL:', error.message);
    return false;
  }
}

testPhaseTransition();
```

#### 3. Integration Tests

**What It Tests:**
- Tech stack selection stores config correctly
- Quality checks run for selected stack
- Self-updating mechanism captures and applies learnings
- Ralph build loop completes a simple project

**Test Project:**
```
tests/fixtures/sample-project/
├── prd.json              # Simple 2-story project
├── expected-output/      # What the built project should look like
└── README.md            # Test instructions
```

### Test Execution

```bash
# Run all tests
npm test

# Run specific test category
node tests/test-skills.js
node tests/test-workflow.js
```

**package.json scripts:**
```json
{
  "scripts": {
    "test": "node tests/run-all-tests.js",
    "test:skills": "node tests/test-skills.js",
    "test:workflow": "node tests/test-workflow.js"
  }
}
```

### Test Coverage Goals

- 100% of phase scripts execute without errors
- 100% of skills are well-formed
- Key user journeys (discovery → PRD → build) work end-to-end
- No crashes or undefined behavior in normal usage

---

## Security Considerations

### Data Protection

**No Secrets in Repository:**
- .gitignore includes: .env, .env.local, .template-config.json (if contains secrets)
- API keys stored in user's environment, not in files
- Claude Code CLI handles authentication separately

**File Permissions:**
- Scripts: 755 (executable by owner, readable by all)
- Config files: 644 (readable/writable by owner, readable by others)
- Sensitive configs: 600 (owner only)

### Script Safety

**Input Validation:**
- User inputs in workflow.sh are validated (y/n, 0-6, etc.)
- No arbitrary code execution from user input
- File paths are validated before operations

**Safe Defaults:**
- Prompt before overwriting files
- Atomic operations where possible
- Backups before destructive changes

### Dependency Security

**Minimal Dependencies:**
- bash, git, jq, Claude Code CLI
- No npm packages or Python libraries in template itself
- User's project may have dependencies, but template doesn't

---

## Performance Considerations

### Optimization Strategies

**Fast Startup:**
- workflow.sh executes in <1 second
- Minimal file I/O
- No external network calls until Claude Code invoked

**Token Efficiency:**
- Skills are concise and focused
- progress.txt consolidation prevents unbounded growth
- Context management: only load relevant files

**Disk Usage:**
- Template itself: <10MB
- progress.txt: managed via consolidation
- Backups: cleaned up after 30 days (optional)

### Monitoring

**Not Applicable:** This is a development tool, not a deployed service. No monitoring infrastructure needed.

**User Feedback:**
- Phase scripts provide clear progress indicators
- Error messages include actionable next steps
- Success confirmations after each phase

---

## Scalability Considerations

### Current Scale (v1)

**Template Size:**
- ~20 skills
- 6 phase scripts
- <10MB total repository size

**Project Support:**
- Single project per template clone
- No concurrent users (single developer workflow)
- Progress tracked per-repository

### Growth Plan

**More Skills:**
- Skills are modular, can add indefinitely
- Skill registry (US-012) helps with discovery
- Community contributions possible

**More Tech Stacks:**
- Add new quality check configurations
- Add framework-specific skills
- Pattern: one SKILL.md per framework

**Template Updates:**
- Users can pull updates from upstream repo
- Self-updating mechanism handles local customizations
- Version tracking in .template-config.json

---

## Architectural Decisions

### Decision 1: Node.js vs Bash/Python for Orchestration

**Choice:** Node.js (JavaScript)
**Reasoning:**
- Cross-platform (Windows, macOS, Linux)
- Rich ecosystem and built-in modules (fs, path, child_process)
- Better async handling and error management than bash
- Native JSON support (no jq dependency)
- Familiar to most developers
- TypeScript support available for type safety
- Better string manipulation and data structures
- Easier to test and maintain

**Trade-offs:**
- Requires Node.js installation (not pre-installed like bash)
- Slightly more complex than simple bash scripts
- Package.json adds configuration overhead

**Mitigation:**
- Node.js 18+ LTS is widely available and easy to install
- Keep scripts simple and well-documented
- Minimal npm dependencies (use built-in modules where possible)

---

### Decision 2: Markdown Skills vs Code Modules

**Choice:** Markdown SKILL.md files
**Reasoning:**
- Human-readable and editable
- Works seamlessly with Claude Code's Skill tool
- Easy to version control and diff
- No execution environment needed
- Self-documenting

**Trade-offs:**
- Can't execute directly (need Claude to interpret)
- No runtime validation
- Harder to test automatically

**Mitigation:** Skill tests validate format and required sections

---

### Decision 3: Single Repo vs Multi-Repo Template

**Choice:** Single repository (monorepo)
**Reasoning:**
- Simple to clone and start
- All phases and skills in one place
- Easy to track template version
- Self-contained system

**Trade-offs:**
- User's project files mix with template files
- Harder to upgrade template in existing projects
- Not ideal for very large projects

**Mitigation:**
- Clear directory structure separation
- .gitignore properly configured
- Future: support for "template as submodule" pattern

---

### Decision 4: prd.md → prd.json Conversion

**Choice:** Human-editable PRD in markdown, machine-readable JSON for build
**Reasoning:**
- Markdown is easy to write and review (Phase 2)
- JSON is easy to parse for Ralph build loop (Phase 6)
- Best of both worlds: human-friendly editing, machine-friendly execution

**Trade-offs:**
- Need conversion step (Phase 6 start)
- Two sources of truth (but prd.md is canonical)
- JSON must be kept in sync if manually edited

**Mitigation:**
- Conversion script validates both files
- prd.json should be treated as generated artifact
- Edit prd.md, regenerate prd.json

---

### Decision 5: Fresh Context per Iteration (Ralph)

**Choice:** Each story implementation starts with fresh Claude context
**Reasoning:**
- Prevents context bloat (token efficiency)
- Forces explicit documentation (progress.txt, AGENTS.md)
- Mimics real-world: new developers joining project
- Encourages clear code patterns

**Trade-offs:**
- Can't remember previous conversation
- May repeat questions
- Needs to read files each time

**Mitigation:**
- Well-structured progress.txt and AGENTS.md
- Clear, self-documenting code
- Pattern consolidation over time

---

## Migration & Integration

### Using the Template

**For New Projects:**
1. Clone template repository
2. Remove `.git` folder (or fork and maintain connection)
3. Run `./one-time-setup.sh`
4. Run `./workflow.sh`
5. Follow phases to build project

**For Existing Projects:**
- Not designed for existing projects
- Could manually copy workflow system
- Better: use template for new features/modules

### Template Updates

**Pulling Updates from Upstream:**
```bash
# If you kept git connection
git remote add template <upstream-url>
git fetch template
git merge template/main

# Resolve conflicts (your customizations vs template updates)
```

**Self-Update via Learning System:**
- Template improves itself through use
- Learnings are project-specific
- Consolidation creates general patterns
- Export/share learnings as new skills

---

## Risks & Mitigations

### Risk 1: Node.js Version Compatibility

**Likelihood:** Low
**Impact:** Medium (blocks users with old Node versions)
**Mitigation:**
- Require Node.js 18+ LTS (widely available)
- Document Node.js version requirement clearly in README
- Use stable, well-supported Node.js features
- Avoid cutting-edge features that require latest versions
- Test on multiple Node.js versions (18, 20, 22)

---

### Risk 2: Claude Code API Changes

**Likelihood:** Medium
**Impact:** High (breaks autonomous build)
**Mitigation:**
- Version pin Claude Code CLI if possible
- Monitor API changes and update promptly
- Skills are declarative (adapt easier than imperative code)
- Community can contribute updates

---

### Risk 3: progress.txt Growth

**Likelihood:** High (intentional design)
**Impact:** Medium (token costs, slow reads)
**Mitigation:**
- Automatic consolidation (US-016)
- Threshold: 50KB or 10,000 lines
- Archive old learnings
- User reviews before consolidation

---

### Risk 4: Skill Conflicts

**Likelihood:** Low
**Impact:** Medium (confusing instructions)
**Mitigation:**
- Skills are scoped to specific tasks
- Clear naming conventions
- Skill registry shows purposes
- User can disable skills

---

### Risk 5: User Abandons Mid-Workflow

**Likelihood:** High (real-world usage)
**Impact:** Low (resumable by design)
**Mitigation:**
- .workflow-state tracks phase
- workflow.sh shows progress on resume
- Each phase produces persistent artifact
- No data loss between phases

---

## Open Questions

- [x] Should one-time-setup.sh prompt for tech stack, or wait until workflow phase 1?
  - **DECIDED:** Phase 1 (discovery interview) to keep setup minimal

- [x] Should skills be git submodules for easier updates?
  - **DECIDED:** No, keep skills inline in v1

- [ ] Should we support multiple profiles (.template-config.json-nodejs, .template-config.json-python)?
  - **Recommendation:** v1 - single profile, v2 - multi-profile support

- [ ] How to handle template version upgrades in existing projects?
  - **Recommendation:** Document manual upgrade path for v1, automated for v2

- [x] Should Ralph be a separate script (phases/6-build.js calls it) or inline?
  - **DECIDED:** Inline in Phase 6 for simplicity

- [ ] Should we use TypeScript for better type safety?
  - **Recommendation:** v1 - plain JavaScript for simplicity, v2 - optional TypeScript

---

## Next Steps

1. ✅ Get user approval on this architecture
2. Implement US-002: Integrate Claudeception skill
3. Implement US-003: Integrate Agent-Browser skill
4. Implement US-004: Integrate Compound-Engineering skill
5. Implement US-007: Tech stack selection
6. Implement US-018: Verify and document Ralph
7. Proceed to Phase 4: Edge Case Analysis
8. Convert prd.md → prd.json (Phase 6 prep)
9. Begin Phase 6: Autonomous Build

---

**Generated:** 2026-01-20
**Architecture Version:** 1.0 Draft
