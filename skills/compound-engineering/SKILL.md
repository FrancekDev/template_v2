# Compound Engineering Skill

## What is Compound Engineering?

Compound Engineering is a methodology and plugin for Claude Code that inverts the traditional software development pattern. Instead of accumulating complexity and technical debt over time, each unit of engineering work makes subsequent units **easier**—not harder.

**Core Philosophy:** "Each unit of engineering work should make subsequent units easier—not harder." — Kieran Klaassen, Every

Traditional development tends to accumulate complexity: each feature adds layers, technical debt grows, and the codebase becomes harder to modify. Compound engineering reverses this trend by emphasizing thorough planning, comprehensive review, and systematic knowledge capture.

## Key Concepts

### The Compound Engineering Cycle

The methodology follows a four-stage iterative process:

```
Plan → Work → Review → Compound → Repeat
```

Each cycle builds on the previous:
- **Plans** inform future plans with architectural patterns
- **Reviews** catch more issues and document learnings
- **Patterns** get documented and reused
- **Knowledge** compounds over time

### The 80/20 Principle

Compound engineering allocates effort asymmetrically:
- **80%** toward planning and review
- **20%** toward actual implementation

This inverts the traditional approach where most time is spent coding and minimal time is spent on design and review. By catching flaws early (at the planning stage), changes remain cheap and architectural quality stays high.

### Voice-to-Feature Pipeline

In practice at Every, engineers use voice input to describe features, which triggers:
1. Research and architectural analysis
2. Detailed GitHub issue generation
3. Parallel agent execution across multiple terminals
4. Human review of architecture (not syntax)
5. Knowledge capture and skill updates

## Installation

The Compound Engineering Plugin is available through the Claude Code marketplace:

```bash
/plugin marketplace add https://github.com/kieranklaassen/compound-engineering-plugin
/plugin install compound-engineering
```

After installation, restart Claude Code to load the plugin.

## Commands

The plugin provides four primary workflow commands:

### `/workflows:plan`

Convert feature ideas into detailed implementation strategies.

**Use this when:**
- Starting a new feature or significant change
- Breaking down complex requirements
- Designing system architecture
- Planning multi-step engineering tasks

**What it does:**
- Analyzes requirements and constraints
- Researches existing patterns in the codebase
- Generates detailed implementation plan
- Identifies potential issues early
- Creates actionable task breakdown

**Example:**
```
/workflows:plan

I want to add user authentication with JWT tokens. The system should support
login, logout, token refresh, and role-based access control.
```

### `/workflows:work`

Execute plans using worktrees and task management.

**Use this when:**
- Ready to implement an approved plan
- Need structured task tracking during implementation
- Working on changes in isolation (git worktrees)
- Want automated progress tracking

**What it does:**
- Creates git worktree for isolated development
- Breaks plan into executable tasks
- Tracks progress with todo list
- Manages implementation workflow
- Ensures quality checks pass before merging

**Example:**
```
/workflows:work

Execute the authentication plan from issue #123
```

### `/workflows:review`

Conduct multi-agent code assessments before merging.

**Use this when:**
- Implementation is complete
- Ready to merge changes
- Want comprehensive code review
- Need to catch issues before production

**What it does:**
- Runs multiple specialized review agents in parallel:
  - Security review agent
  - Performance review agent
  - Code quality review agent
  - Documentation review agent
- Identifies potential bugs and vulnerabilities
- Suggests improvements
- Validates against best practices
- Ensures tests pass and coverage is adequate

**Example:**
```
/workflows:review

Review the authentication implementation in branch feature/jwt-auth
```

### `/workflows:compound`

Record insights to streamline subsequent work.

**Use this when:**
- Completing a feature or story
- After fixing a significant bug
- Discovering useful patterns or gotchas
- Want to improve future iterations

**What it does:**
- Extracts reusable patterns from completed work
- Updates CLAUDE.md with project-specific guidelines
- Documents architectural decisions
- Records common pitfalls and solutions
- Updates skill files with new knowledge
- Creates compounding improvements for future work

**Example:**
```
/workflows:compound

Capture learnings from the JWT authentication implementation:
- Token storage patterns
- Refresh token flow design
- Security considerations we discovered
```

## When to Use Compound Engineering

### Best Use Cases

1. **Complex Multi-Step Projects**
   - Features requiring architectural design
   - Changes affecting multiple systems
   - Integration of new technologies
   - Large refactoring efforts

2. **Team Collaboration**
   - Parallel development by multiple agents
   - Distributed task execution
   - Maintaining consistent code quality
   - Knowledge sharing across iterations

3. **Long-Term Codebases**
   - Projects that will evolve over time
   - Systems requiring maintainability
   - Codebases with multiple contributors
   - Products with frequent iterations

4. **Quality-Critical Systems**
   - Applications requiring thorough review
   - Security-sensitive implementations
   - Performance-critical code
   - Production systems with high uptime requirements

### When NOT to Use

- Single-file quick fixes
- Trivial bug fixes
- Proof-of-concept throwaway code
- Learning exercises or experiments

## Integration with This Template

Compound engineering aligns perfectly with this template's autonomous workflow:

### Phase 2: PRD Generation
Use `/workflows:plan` after the product interview to create detailed user stories and acceptance criteria.

### Phase 6: Build Phase
The autonomous build loop follows compound engineering principles:
- One story at a time (focused work)
- Quality checks before commit (review)
- progress.txt updates (compound knowledge)
- AGENTS.md updates (pattern capture)

### Skill Integration
The `/workflows:compound` command can automatically update:
- `progress.txt` - iteration learnings
- `skills/*/SKILL.md` - skill improvements
- `AGENTS.md` files - architectural patterns
- `CLAUDE.md` - agent instructions

## Best Practices

### 1. Plan Before Coding

Always start with `/workflows:plan` for non-trivial features. Spend time on architecture. A well-designed plan makes implementation straightforward.

### 2. Review Comprehensively

Use `/workflows:review` before every merge. Multiple specialized agents catch different types of issues. Early detection saves debugging time.

### 3. Capture Knowledge Systematically

Run `/workflows:compound` after completing each story. Document patterns while they're fresh. Your future self will thank you.

### 4. Use Parallel Execution

Leverage multiple terminals for parallel agent work:
- Terminal 1: Frontend implementation
- Terminal 2: Backend API development
- Terminal 3: Test writing
- Terminal 4: Documentation updates

### 5. Maintain Quality Thresholds

Never skip quality checks. Broken code is never "good enough for now." Fix issues immediately or they compound negatively.

### 6. Voice Input for Efficiency

Use voice input for complex feature descriptions. Speaking is faster than typing and captures nuance better.

### 7. Trust the Process

The 80/20 split feels counterintuitive at first. Resist the urge to "just start coding." Proper planning makes implementation easier, not slower.

## Examples

### Example 1: Adding a New API Endpoint

```bash
# Plan phase
/workflows:plan

I need a REST API endpoint for searching products. Requirements:
- GET /api/products/search?q=<query>&category=<cat>&maxPrice=<price>
- Returns paginated results (20 per page)
- Supports filtering by category and price range
- Includes relevance scoring
- Response time under 200ms

# After reviewing plan, execute
/workflows:work

Implement the product search API from the approved plan

# After implementation, review
/workflows:review

Review the product search implementation in feature/product-search

# After successful review, capture learnings
/workflows:compound

Document the search implementation patterns:
- How we structured the query builder
- The pagination approach we used
- Performance optimization techniques discovered
```

### Example 2: Complex Refactoring

```bash
# Plan phase
/workflows:plan

Refactor the authentication system to support OAuth providers
(Google, GitHub, Apple) while maintaining backwards compatibility
with existing JWT-based auth.

# Work phase (after plan approval)
/workflows:work

Execute the OAuth refactoring plan using the strategy outlined

# Review phase
/workflows:review

Multi-agent review of OAuth implementation:
- Security review for token handling
- Performance check for provider requests
- Code quality and maintainability
- Backwards compatibility validation

# Compound phase
/workflows:compound

Capture OAuth integration patterns for future provider additions:
- Provider interface design
- Token exchange flows
- Error handling strategies
- Testing patterns for auth systems
```

### Example 3: Bug Fix with Learning

```bash
# For significant bugs, plan the fix
/workflows:plan

Fix race condition in payment processing where duplicate charges
can occur when user clicks "Pay" multiple times rapidly.

# Execute fix
/workflows:work

Implement the payment idempotency solution from plan

# Review thoroughly (financial code!)
/workflows:review

Security and correctness review of payment fix

# Capture the learning
/workflows:compound

Document the idempotency pattern:
- Using request IDs to prevent duplicates
- Database-level constraints we added
- Testing approach for race conditions
- Why this pattern prevents future similar bugs
```

## Integration with Claudeception

Compound engineering and Claudeception work together synergistically:

**Compound Engineering** provides the workflow structure:
- How to plan work
- How to execute systematically
- How to review comprehensively

**Claudeception** provides the learning extraction:
- Identifies what knowledge is reusable
- Converts learnings into skill updates
- Manages skill evolution over time

Use them together:
```bash
# After completing work with compound engineering
/workflows:compound  # Capture immediate learnings

# Periodically review and extract skills
/claudeception       # Convert learnings into reusable skills
```

## Technical Stack Requirements

- **Claude Code** (required) - Base platform
- **Git** (required) - For worktree management
- **Multiple terminal sessions** (recommended) - For parallel execution
- **Voice input tools** (optional) - For efficiency
- **Claude Code Max subscription** (recommended) - For best model access

## Troubleshooting

### Plugin Not Found After Installation

**Solution:** Restart Claude Code after running `/plugin install compound-engineering`

### Commands Not Working

**Solution:** Verify plugin is installed:
```bash
/plugin list
```

Should show `compound-engineering` in the list.

### Workflows Failing

**Solution:** Ensure you have:
1. Git repository initialized
2. Working directory is clean (no uncommitted changes in wrong places)
3. Sufficient permissions for creating worktrees

### Review Taking Too Long

**Solution:** Review agents run in parallel but can take time for large changes. Consider:
- Breaking large changes into smaller pieces
- Reviewing incrementally during implementation
- Using focused review on critical sections

## Resources

- **GitHub Repository:** [EveryInc/compound-engineering-plugin](https://github.com/kieranklaassen/compound-engineering-plugin)
- **Article:** [Compound Engineering With Claude Code](https://www.thisisuncharted.co/p/ai-agents-100x-engineers-every)
- **Anthropic Documentation:** [Claude Code Skills](https://code.claude.com/docs/en/skills)
- **Related Skills:** US-002 (Claudeception), US-006a (Learning Capture)

## Related User Stories

- **US-002:** Claudeception skill (learning extraction)
- **US-006a:** Capture learnings in progress.txt
- **US-006b:** User review and approval workflow
- **US-006c:** Apply approved updates to skills
- **US-018:** Ralph autonomous build loop

## Philosophy: Why This Matters

Traditional development accumulates technical debt. Each feature adds complexity. The codebase becomes harder to work with over time. Modifications take longer. Bugs multiply.

Compound engineering inverts this pattern. Each feature:
- Documents patterns for reuse
- Improves tooling for future work
- Captures knowledge systematically
- Makes the next feature easier

The result: development **accelerates** over time rather than slowing down. The codebase becomes **easier** to work with, not harder. Quality **improves** with each iteration.

This is the power of compound engineering: turning software development from a depreciating asset into an appreciating one.
