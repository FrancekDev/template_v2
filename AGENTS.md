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

#### Error Handling and Retries (ralph-loop.sh)
- **Error Detection**: Parse command output for specific error patterns using grep
  - Rate limits: "rate limit", "429", "too many requests"
  - Server errors: "500", "503", "internal error", "timeout"
  - Network errors: "connection refused", "connection reset", "network error"
  - Auth errors: "unauthorized", "401", "403"
- **Retry Strategy**: Exponential backoff with configurable max attempts
  - Formula: `base_delay * (2 ** (attempt - 1))` capped at 60s
  - Sequence: 5s → 10s → 20s → 40s → 60s
  - Default: 3 retry attempts (configurable via MAX_API_RETRIES)
- **Error Handling by Type**:
  - Rate limits/server errors/network errors: Retry with backoff
  - Auth errors: Fail immediately, require user intervention
  - Other errors: Return immediately, don't retry
- **Context Management**: Kill existing processes before retry to ensure fresh context
- **Function Pattern**: `retry_claude_command()` encapsulates all retry logic and returns exit code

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
