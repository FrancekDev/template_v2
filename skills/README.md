# Skills Directory

This directory contains specialized skills that extend Claude Code's capabilities throughout the project workflow. Each skill is a focused module that provides domain-specific knowledge, patterns, and guidance.

## Available Skills

### Workflow Skills

Skills that guide different phases of the project lifecycle.

#### 1. Interview (`interview/`)
**Category:** Workflow
**Phase:** Phase 1 - Discovery
**Purpose:** Conduct structured discovery interviews to gather product requirements.

Guides Claude through a comprehensive interview process covering:
- Problem and solution definition
- Target user identification
- Core feature requirements
- Success metrics
- Technical constraints

**Usage:** Automatically invoked during Phase 1 (discovery interview).

**Dependencies:** None

---

#### 2. PRD Generation (`prd/`)
**Category:** Workflow
**Phase:** Phase 2 - PRD Creation
**Purpose:** Transform interview notes into actionable Product Requirements Documents.

Converts discovery notes into structured PRDs with:
- Clear problem statements
- User personas
- Detailed user stories
- Acceptance criteria
- Technical considerations

**Usage:** Automatically invoked during Phase 2 (PRD generation).

**Dependencies:** Requires `tasks/interview-notes.md` from Phase 1

---

#### 3. Architecture Planning (`architecture/`)
**Category:** Workflow
**Phase:** Phase 3 - Architecture
**Purpose:** Design technical architecture based on PRD requirements.

Creates comprehensive architecture plans covering:
- Technology stack selection
- Database schema design
- API structure
- Frontend/backend separation
- Third-party integrations
- Security considerations

**Usage:** Automatically invoked during Phase 3 (architecture planning).

**Dependencies:** Requires `tasks/prd.md` from Phase 2

---

#### 4. Edge Case Analysis (`edge-cases/`)
**Category:** Workflow
**Phase:** Phase 4 - Edge Cases
**Purpose:** Identify edge cases, error scenarios, and missing requirements.

Systematically analyzes user stories across seven dimensions:
1. Authentication & Authorization
2. Input Validation
3. Error Handling
4. Concurrent Operations
5. Data Integrity
6. Performance & Scale
7. User Experience

**Usage:** Automatically invoked during Phase 4 (edge case analysis).

**Dependencies:** Requires `tasks/prd.md` from Phase 2

---

#### 5. Story Quality Validation (`story-quality/`)
**Category:** Workflow
**Phase:** Phase 5 - Story Quality
**Purpose:** Ensure all user stories meet quality standards for autonomous building.

Validates stories against criteria:
- Clear and concise descriptions
- Testable acceptance criteria
- Appropriate scope and complexity
- Proper dependency management
- Implementation guidance

**Usage:** Automatically invoked during Phase 5 (story quality validation).

**Dependencies:** Requires `tasks/prd.md` from Phases 2 and 4

---

### Engineering Skills

Skills that provide domain-specific engineering knowledge and best practices.

#### 6. Compound Engineering (`compound-engineering/`)
**Category:** Engineering
**Purpose:** Apply compound engineering methodology where each unit of work makes subsequent work easier.

Core principles:
- 80% effort on planning and review, 20% on implementation
- Thorough planning prevents complexity accumulation
- Comprehensive review catches issues early
- Systematic knowledge capture for future reference

Key workflows:
- `/plan` - Create detailed implementation plans
- `/work` - Execute work with quality focus
- `/review` - Multi-agent code review
- `/compound` - Document learnings

**Usage:** Invoke manually via `/compound-engineering` or specific sub-workflows.

**Dependencies:** None (optional: Git for version control)

---

#### 7. React Best Practices (`react-best-practices/`)
**Category:** Engineering - Frontend
**Purpose:** Apply Vercel's production-tested React and Next.js best practices.

Contains 40+ optimization rules across 8 priority categories:
1. Eliminating waterfalls (CRITICAL)
2. Optimizing bundle size
3. Preventing unnecessary re-renders
4. Server-side efficiency
5. Image and font optimization
6. Third-party script management
7. Memory leak prevention
8. Accessibility and SEO

**Usage:** Reference during React/Next.js development for performance optimization guidance.

**Dependencies:** React or Next.js project

---

#### 8. Agent-Browser (`agent-browser/`)
**Category:** Engineering - Testing
**Purpose:** Enable browser automation for testing, verification, and web interaction.

Supports two implementations:
- **Dev-Browser** (SawyerHood): Persistent browser state, LLM-friendly DOM
- **Agent-Browse** (Browserbase): Natural language instructions, context-efficient

Use cases:
- Frontend development and testing
- QA and E2E testing
- Web scraping and data extraction
- Bug reproduction and documentation

**Usage:** Install via plugin marketplace, then invoke for browser automation tasks.

**Dependencies:** Browser automation plugin (dev-browser or agent-browse)

---

### Meta Skills

Skills that improve the system itself through learning and knowledge capture.

#### 9. Claudeception (`claudeception/`)
**Category:** Meta - Learning
**Purpose:** Continuous learning system that extracts and preserves knowledge from work sessions.

Automatically captures:
- Reusable code patterns
- Architectural decisions
- Debugging insights
- Common gotchas
- Effective tool usage

Creates:
- New SKILL.md files for major discoveries
- AGENTS.md updates for directory-specific patterns
- progress.txt entries for session learnings

**Usage:**
- Automatic: Triggered after debugging sessions or on `/claudeception` command
- Manual: "Save this as a skill" or "What did we learn?"
- Workflow integration: Captures learnings after each user story completion

**Dependencies:** None

---

## How to Use Skills

### Automatic Invocation

Skills are automatically invoked during workflow phases:

```bash
./workflow.sh  # Select phase, skill loads automatically
```

### Manual Invocation

Use skills directly via Claude Code:

```bash
# Through skill command
/claudeception              # Review session learnings
/compound-engineering       # Apply compound engineering methodology

# Through natural language
"Use the React best practices skill to optimize this component"
"Apply edge case analysis to this user story"
```

### During Development

Reference skills for guidance:

1. Open the skill's SKILL.md file
2. Read relevant sections
3. Apply patterns to your code
4. Document new learnings in progress.txt

## Skill Structure

Each skill follows a consistent structure:

```
skills/
└── skill-name/
    └── SKILL.md          # Complete skill documentation
```

### SKILL.md Format

```markdown
# Skill Name

## What is This?
Brief description of the skill's purpose

## When to Use This Skill
Trigger conditions and use cases

## How It Works
Detailed explanation of skill behavior

## Usage Examples
Concrete examples and code samples

## Best Practices
Guidelines for effective skill application
```

## Adding Custom Skills

To add your own skills to the template:

### 1. Create Skill Directory

```bash
mkdir -p skills/your-skill-name
```

### 2. Write SKILL.md

Create `skills/your-skill-name/SKILL.md` following the structure above.

Include:
- Clear description of what the skill does
- When and why to use it
- Concrete examples
- Dependencies (if any)

### 3. Document in This README

Add your skill to the appropriate category in this file:
- Workflow skills (if part of the 6-phase process)
- Engineering skills (if domain-specific knowledge)
- Meta skills (if system-improving capability)

### 4. Update WORKFLOW.md

If your skill integrates with the workflow, document it in WORKFLOW.md.

### 5. Test the Skill

```bash
# Verify skill is loadable
# (Through Claude Code interface)

# Test skill invocation
# Provide examples in your documentation
```

## Skill Categories Explained

### Workflow Skills
Guide specific phases of the project lifecycle. Automatically invoked during `./workflow.sh`. Examples: interview, PRD generation, architecture planning.

### Engineering Skills
Provide domain-specific technical knowledge. Referenced during development. Examples: React best practices, browser automation.

### Meta Skills
Improve the system itself through learning and optimization. Create new knowledge from sessions. Example: Claudeception.

## Skill Discovery

### List All Skills

```bash
./lib/list-skills.sh
```

Shows:
- Skill name and category
- Brief description
- Dependencies
- Invocation method

### View Skill Details

```bash
cat skills/skill-name/SKILL.md
```

Or open in your editor:

```bash
$EDITOR skills/skill-name/SKILL.md
```

## Skill Dependencies

Some skills depend on others or on specific files:

| Skill | Dependencies |
|-------|-------------|
| Interview | None |
| PRD Generation | interview-notes.md from Phase 1 |
| Architecture | prd.md from Phase 2 |
| Edge Cases | prd.md from Phase 2 |
| Story Quality | prd.md from Phases 2 & 4 |
| Compound Engineering | None (Git recommended) |
| React Best Practices | React or Next.js project |
| Agent-Browser | Browser automation plugin |
| Claudeception | None |

## Skills and the Build Loop

During Phase 6 (autonomous build), skills are used as follows:

1. **CLAUDE.md** instructs the agent on how to build iteratively
2. **progress.txt** provides learnings from previous iterations (via Claudeception)
3. **AGENTS.md** files in directories provide local context
4. **React Best Practices** guide frontend implementation
5. **Compound Engineering** principles inform code quality

The agent can invoke skills manually during the build if needed.

## Troubleshooting

### Skill Not Found

```bash
# Verify skill exists
ls -la skills/skill-name/SKILL.md

# Check SKILL.md formatting
head -20 skills/skill-name/SKILL.md
```

### Skill Won't Load

Common issues:
- SKILL.md missing or empty
- Invalid markdown formatting
- Skill name mismatch (directory vs invocation name)

Fix:
1. Verify file exists and is readable
2. Check markdown syntax
3. Ensure skill directory matches invocation name

### Skill Not Working as Expected

1. Read the full SKILL.md documentation
2. Check dependencies are met
3. Review examples in the skill file
4. Consult progress.txt for similar issues in past iterations

## Contributing Skills

Found a useful pattern? Create a skill!

1. Document the pattern in progress.txt first (via Claudeception)
2. If the pattern proves reusable across projects, extract to a SKILL.md
3. Follow the skill structure outlined above
4. Update this README with your skill's documentation

See CONTRIBUTING.md for detailed guidelines.

## Further Reading

- **WORKFLOW.md** - How skills integrate with the 6-phase workflow
- **CLAUDE.md** - How the autonomous agent uses skills during building
- **progress.txt** - Learnings captured by Claudeception skill
- **CONTRIBUTING.md** - How to add new skills to the template
