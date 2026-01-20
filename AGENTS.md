# Agent Memory - Project Root

This file provides guidance for future AI agent iterations working on this codebase.
It contains patterns, conventions, and gotchas specific to this project.

## Project Structure

```
.
├── src/                  # Source code
├── tests/                # Test files
├── prd.json              # Product requirements and task tracking
├── progress.txt          # Iteration history and learnings
├── CLAUDE.md             # Agent workflow instructions
└── AGENTS.md             # This file - codebase patterns and conventions
```

## Development Workflow

### Quality Checks
All changes must pass these checks before committing:
- Typecheck: `npm run typecheck`
- Lint: `npm run lint`
- Tests: `npm test`

### Commit Convention
```
feat: [STORY-ID] brief description

- Detail 1
- Detail 2

Tests: passing
Checks: all passing
```

## Architecture Patterns

(These will be filled in as the codebase develops)

### Code Organization
- Document how code is organized when structure emerges
- Note any module boundaries or layers

### State Management
- Document state management approach when implemented

### API Patterns
- Document API call patterns, error handling, retries when implemented

## Testing Patterns

(Document testing approaches as tests are written)

### Unit Tests
- Testing framework used
- Common patterns
- Mocking strategies

### Integration Tests
- How integration tests are structured
- Test data management

## Common Gotchas

(Add gotchas and solutions as they're discovered)

## Dependencies

(List key dependencies and their purposes as they're added)

## Future Iteration Notes

- When working in a specific directory, create/update an AGENTS.md file there
- Keep documentation focused on patterns, not specific implementations
- Update this file when you discover general patterns that apply project-wide
