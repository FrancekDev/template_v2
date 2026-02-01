# Claudeception - Continuous Learning System

Claudeception is a continuous learning system that extracts reusable knowledge from work sessions and creates new skills automatically.

## What is Claudeception?

Claudeception analyzes your development sessions to identify valuable patterns, learnings, and insights. It then extracts this knowledge into reusable skills that can be applied to future projects. This creates a self-improving workflow where each project makes the system smarter.

## When to Use Claudeception

Claudeception is automatically triggered in these scenarios:

1. **After /claudeception command** - Manually review session learnings
2. **User requests skill extraction** - When you say "save this as a skill" or "extract a skill from this"
3. **After debugging sessions** - Non-obvious debugging, workarounds, or trial-and-error discoveries
4. **Asking for insights** - "What did we learn?" queries
5. **At the end of iterations** - Automatically capture learnings from completed user stories

## How It Works

### 1. Session Analysis

Claudeception reviews your work session and identifies:
- **Patterns discovered** - Reusable code patterns, architectural decisions
- **Gotchas encountered** - Edge cases, common mistakes, platform quirks
- **Problem-solving approaches** - Debugging strategies that worked
- **Best practices** - Conventions that improved code quality
- **Tool usage** - Effective ways to use frameworks, libraries, or tools

### 2. Knowledge Extraction

The system extracts knowledge into structured formats:
- **Skills** - New SKILL.md files for major discoveries
- **AGENTS.md updates** - Directory-specific patterns added to existing files
- **progress.txt entries** - Session-specific learnings logged for reference

### 3. Quality Filtering

Not everything becomes a skill. Claudeception filters for:
- **Reusability** - Is this useful beyond the current project?
- **Generalizability** - Can this apply to similar problems?
- **Clarity** - Is the learning well-articulated and actionable?
- **Non-obviousness** - Is this something that required discovery?

## How to Invoke Claudeception

### Manual Invocation

```bash
# Review learnings from current session
/claudeception
```

Or ask naturally:
- "What did we learn from fixing that bug?"
- "Save this debugging approach as a skill"
- "Extract a skill from this session"

### Automatic Invocation

Claudeception runs automatically:
- After completing each user story in the build phase
- When CLAUDE.md instructions call for progress.txt updates
- After significant debugging or problem-solving sessions

## What Gets Captured

### Good Learning Examples

**Pattern Discovery:**
```markdown
## Database Connection Pooling

Learned that the codebase uses a singleton pattern for DB connections,
initialized in `db/connection.ts`. All queries should use `getConnection()`
rather than creating new connections.

Pattern:
```typescript
import { getConnection } from '@/db/connection';
const result = await getConnection().query(...);
```
```

**Gotcha Documentation:**
```markdown
## React State Updates in Callbacks

Gotcha: State updates in event handlers need `useCallback` wrapper to
avoid stale closures.

Solution: Always wrap state-updating callbacks:
```typescript
const handleClick = useCallback(() => {
  setCount(c => c + 1);  // Use updater function
}, []);
```
```

**Debugging Insight:**
```markdown
## API Rate Limiting Detection

When API calls fail silently, check for rate limit headers:
- `X-RateLimit-Remaining: 0` indicates rate limiting
- Add exponential backoff with jitter
- Log rate limit resets for visibility
```

### What NOT to Capture

Avoid capturing:
- **Temporary hacks** - "Quick fix, will refactor later"
- **Project-specific details** - Hardcoded values, specific file paths
- **Obvious information** - Standard library usage, common patterns
- **Incomplete insights** - Half-formed ideas or speculative theories

## Output Formats

### SKILL.md Files

Created for major discoveries with broad applicability:
```
skills/
  ├── react-hooks-patterns/
  │   └── SKILL.md
  ├── api-error-handling/
  │   └── SKILL.md
  └── claudeception/
      └── SKILL.md
```

### AGENTS.md Updates

Directory-specific patterns added to existing files:
```
src/
  components/
    ├── Button.tsx
    ├── Input.tsx
    └── AGENTS.md  ← Updated with component patterns
```

### progress.txt Entries

Session-specific learnings logged chronologically:
```markdown
## [US-015] - Implement Authentication

**Date**: 2026-01-21 14:30
**Status**: ✓ Complete

### Learnings for Future Iterations
- JWT tokens stored in httpOnly cookies for security
- Refresh token rotation implemented in auth middleware
- Password hashing uses bcrypt with cost factor 12
```

## Best Practices

### 1. Be Specific

❌ **Bad**: "Fixed the bug"
✅ **Good**: "Race condition in useEffect - cleanup function wasn't canceling pending API calls"

### 2. Include Context

❌ **Bad**: "Use Redux for state"
✅ **Good**: "Use Redux for global state shared across 3+ components; Context API for single-tree state"

### 3. Document the "Why"

❌ **Bad**: "Changed timeout to 5000ms"
✅ **Good**: "Increased timeout to 5000ms because third-party API takes 3-4s to respond under load"

### 4. Add Code Examples

Always include:
- Before/after code snippets
- Working examples of the pattern
- Common mistakes to avoid

### 5. Categorize Learnings

Tag learnings by type:
- **Architecture** - System design decisions
- **Testing** - Test strategies and patterns
- **Performance** - Optimization techniques
- **Security** - Security considerations
- **Debugging** - Problem-solving approaches

## Integration with Build Phase

During autonomous builds (phase 6), Claudeception:

1. **After each story completion:**
   - Agent reviews changes made
   - Extracts learnings following progress.txt format
   - Appends to progress.txt automatically

2. **At iteration end:**
   - Consolidates repetitive patterns
   - Identifies candidates for new skills
   - Updates AGENTS.md files in modified directories

3. **User review (US-006b):**
   - User reviews proposed changes
   - Can approve, reject, or edit learnings
   - Only approved learnings update skill files

## Example Workflow

```bash
# 1. Work on a user story
# (Fix complex bug, implement feature, etc.)

# 2. Complete the story and commit
git add .
git commit -m "feat: US-042 add rate limiting"

# 3. Claudeception extracts learnings automatically
# → Appends to progress.txt
# → Identifies reusable patterns

# 4. Review learnings (optional)
./lib/learning.sh review

# 5. Approve updates to skills
# → AGENTS.md updated with patterns
# → New SKILL.md created if warranted
```

## Skill Evolution

Over time, Claudeception builds a knowledge base:

**Session 1:** Discover that API uses cursor-based pagination
**Session 3:** Learn that cursor pagination requires indexed columns
**Session 7:** Extract "Pagination Patterns" skill with complete guidance

This creates a virtuous cycle where each project improves the template.

## Quality Checklist

Before saving a learning, ask:

- [ ] Is this insight reusable in future projects?
- [ ] Is the explanation clear and actionable?
- [ ] Are code examples included?
- [ ] Is this genuinely non-obvious?
- [ ] Does it help avoid mistakes or save time?
- [ ] Is it properly categorized?

## Troubleshooting

**Problem:** Claudeception extracts too many trivial learnings
**Solution:** Raise the bar - only capture insights that took >5 minutes to discover

**Problem:** Learnings are too vague to be useful
**Solution:** Add concrete examples, code snippets, and specific file references

**Problem:** progress.txt is growing too large
**Solution:** Run consolidation (US-016) to archive old entries and extract patterns

## Related Features

- **US-006a** - Automatic learning capture in build phase
- **US-006b** - User review and approval workflow
- **US-006c** - Apply approved updates to skills
- **US-016** - Progress consolidation tool

## Next Steps

After integrating Claudeception:

1. Complete one user story and observe automatic learning capture
2. Review the progress.txt entry format
3. Practice manual skill extraction with `/claudeception`
4. Set up the review workflow (US-006b)
5. Start building your project-specific knowledge base

---

**Remember:** The goal is continuous improvement. Each session should leave the template slightly smarter than before.
