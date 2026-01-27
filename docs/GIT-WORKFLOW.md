# Git Workflow Guide

This guide explains basic git workflow for working with this template.

## Table of Contents

1. [Initial Setup](#initial-setup)
2. [Basic Workflow](#basic-workflow)
3. [Branching Strategy](#branching-strategy)
4. [Commit Message Guidelines](#commit-message-guidelines)
5. [Common Git Commands](#common-git-commands)
6. [Working with Remote Repositories](#working-with-remote-repositories)
7. [Troubleshooting](#troubleshooting)

---

## Initial Setup

### Configure Git (First Time Only)

```bash
# Set your name and email
git config --global user.name "Your Name"
git config --global user.email "your.email@example.com"

# Use the commit message template (optional but recommended)
git config commit.template .gitmessage

# Set default branch name to 'main'
git config --global init.defaultBranch main
```

### Initialize Repository

If you haven't already initialized git in your project:

```bash
# Initialize git repository
git init

# Add all files
git add .

# Create initial commit
git commit -m "chore: Initial commit from template"
```

---

## Basic Workflow

The standard git workflow follows these steps:

```bash
# 1. Check status of your working directory
git status

# 2. See what changed
git diff

# 3. Stage files for commit
git add filename.txt              # Add specific file
git add src/                      # Add directory
git add .                         # Add all changed files (use with caution)

# 4. Commit changes
git commit                        # Opens editor with .gitmessage template
git commit -m "feat: Add feature" # Quick commit with message

# 5. View commit history
git log                           # Full history
git log --oneline                 # Compact view
git log --graph --oneline --all   # Visual branch history
```

### Daily Development Cycle

```bash
# Morning: Start fresh
git pull                          # Get latest changes from remote

# During work: Commit frequently
git add src/feature.ts
git commit -m "feat: US-123 Add feature component"

# End of day: Push to remote
git push                          # Push to default remote branch
git push origin feature-branch    # Push to specific branch
```

---

## Branching Strategy

### Simple Branching Model

This template uses a simple branching model:

- **main** - Production-ready code
- **feature/*** - Feature branches for new work
- **fix/*** - Bugfix branches

### Working with Branches

```bash
# Create new branch
git branch feature/user-auth      # Create branch
git checkout feature/user-auth    # Switch to branch
git checkout -b feature/user-auth # Create and switch (shorthand)

# List branches
git branch                        # Local branches
git branch -r                     # Remote branches
git branch -a                     # All branches

# Switch between branches
git checkout main                 # Switch to main
git checkout feature/user-auth    # Switch to feature branch

# Delete branch
git branch -d feature/user-auth   # Delete local branch (safe)
git branch -D feature/user-auth   # Force delete local branch
git push origin --delete feature/user-auth  # Delete remote branch

# Merge branch into main
git checkout main                 # Switch to main
git merge feature/user-auth       # Merge feature into main
```

### Branch Naming Conventions

Use descriptive names that indicate the purpose:

```bash
feature/add-login-page
feature/user-authentication
fix/header-alignment
fix/api-timeout-error
docs/update-readme
chore/update-dependencies
```

---

## Commit Message Guidelines

This template includes a commit message template (`.gitmessage`). Use it!

### Format

```
<type>: <subject>

<body>

<footer>
```

### Types

- **feat**: New feature
- **fix**: Bug fix
- **docs**: Documentation changes
- **style**: Code style (formatting, no logic change)
- **refactor**: Code refactoring
- **test**: Adding or updating tests
- **chore**: Build, CI, or tooling changes

### Examples

#### Simple commit:
```
feat: Add user login page
```

#### Detailed commit:
```
feat: US-015 Add GitHub workflow integration

- Created .gitmessage template
- Added docs/GIT-WORKFLOW.md with git basics
- Updated .gitignore with workflow state files

Tests: passing
Checks: all passing
```

#### Bug fix:
```
fix: Resolve header alignment issue

The header was misaligned on mobile devices due to
incorrect flexbox settings. Updated CSS to use proper
flex properties.

Fixes #42
```

### Commit Message Best Practices

1. **Use imperative mood**: "Add feature" not "Added feature"
2. **Keep subject under 72 characters**
3. **Separate subject from body with blank line**
4. **Explain what and why, not how**
5. **Reference issue/story IDs**: "US-015" or "#42"
6. **Include test status**: "Tests: passing" or "Tests: N/A"

---

## Common Git Commands

### Viewing Changes

```bash
# See unstaged changes
git diff

# See staged changes
git diff --staged

# See changes in specific file
git diff filename.txt

# See changes between branches
git diff main feature/user-auth

# See changes between commits
git log                           # Get commit hashes
git diff abc123 def456            # Compare two commits
```

### Undoing Changes

```bash
# Discard changes in working directory (DESTRUCTIVE)
git checkout -- filename.txt      # Discard changes to file
git checkout -- .                 # Discard all changes (be careful!)

# Unstage file (keep changes in working directory)
git reset filename.txt            # Unstage specific file
git reset                         # Unstage all files

# Undo last commit (keep changes)
git reset --soft HEAD~1           # Undo commit, keep staged
git reset HEAD~1                  # Undo commit, keep unstaged

# Undo last commit (discard changes) (DESTRUCTIVE)
git reset --hard HEAD~1           # Undo commit and discard changes

# Revert a commit (creates new commit)
git revert abc123                 # Create commit that undoes abc123
```

### Stashing Changes

Temporarily save changes without committing:

```bash
# Save current changes
git stash                         # Stash all changes
git stash save "WIP: feature"     # Stash with message

# View stashes
git stash list

# Apply stashed changes
git stash pop                     # Apply and remove latest stash
git stash apply                   # Apply but keep stash
git stash apply stash@{1}         # Apply specific stash

# Delete stash
git stash drop                    # Delete latest stash
git stash clear                   # Delete all stashes
```

---

## Working with Remote Repositories

### Adding Remote

```bash
# Add remote repository
git remote add origin https://github.com/username/repo.git

# View remotes
git remote -v

# Change remote URL
git remote set-url origin https://github.com/username/new-repo.git

# Remove remote
git remote remove origin
```

### Pushing and Pulling

```bash
# Push to remote
git push                          # Push current branch
git push origin main              # Push main to origin
git push -u origin feature-branch # Push and set upstream

# Pull from remote
git pull                          # Pull current branch
git pull origin main              # Pull main from origin

# Fetch without merging
git fetch                         # Fetch all branches
git fetch origin                  # Fetch from origin
git fetch origin main             # Fetch main from origin
```

### GitHub-Specific Commands (using `gh` CLI)

If you have the GitHub CLI installed:

```bash
# Create repository on GitHub
gh repo create my-project --public --source=. --remote=origin

# Clone repository
gh repo clone username/repo

# Create pull request
gh pr create --title "Add feature" --body "Description"

# View pull requests
gh pr list
gh pr view 123

# Create issue
gh issue create --title "Bug: Something broke" --body "Details..."

# View issues
gh issue list
gh issue view 42
```

---

## Troubleshooting

### Common Issues

#### "Your branch is behind origin/main"

```bash
# Pull latest changes
git pull origin main
```

#### "Merge conflicts"

```bash
# 1. Open conflicted files (marked with <<<<<<<, =======, >>>>>>>)
# 2. Resolve conflicts manually
# 3. Stage resolved files
git add filename.txt
# 4. Complete merge
git commit
```

#### "Detached HEAD state"

```bash
# Create a branch from current state
git checkout -b recovery-branch

# Or return to main branch (lose changes)
git checkout main
```

#### "Permission denied (publickey)"

```bash
# Generate SSH key
ssh-keygen -t ed25519 -C "your.email@example.com"

# Add to ssh-agent
eval "$(ssh-agent -s)"
ssh-add ~/.ssh/id_ed25519

# Add public key to GitHub (copy this output)
cat ~/.ssh/id_ed25519.pub
```

#### "Large file in commit"

```bash
# If you accidentally committed a large file:
# 1. Remove from staging
git rm --cached large-file.bin

# 2. Add to .gitignore
echo "large-file.bin" >> .gitignore

# 3. Commit the removal
git commit -m "chore: Remove large file from tracking"
```

### Checking Repository Health

```bash
# Check repository status
git status

# Verify remote connections
git remote -v

# Check for uncommitted changes
git diff --stat

# View recent commits
git log --oneline -10

# Check branch tracking
git branch -vv
```

---

## Integration with Template Workflow

This template's autonomous workflow (described in WORKFLOW.md) integrates with git:

### Phase 6: Build

The build phase (Ralph loop) automatically:
- Runs quality checks before commits
- Creates commits with proper formatting
- Updates progress.txt with learnings
- Marks user stories complete in prd.json

**Commit format used by build loop:**
```
feat: [STORY-ID] brief description

- Implementation detail 1
- Implementation detail 2

Tests: passing
Checks: all passing
```

### Manual Override

You can always make manual commits outside the build loop:

```bash
# Manual commit during development
git add src/new-feature.ts
git commit -m "feat: US-042 Add new feature component"

# Manual commit for docs
git add docs/API.md
git commit -m "docs: Update API documentation"
```

---

## Best Practices

1. **Commit often**: Small, focused commits are better than large ones
2. **Write clear messages**: Future you will thank present you
3. **Don't commit secrets**: Never commit API keys, passwords, or credentials
4. **Use .gitignore**: Keep generated files and dependencies out of git
5. **Pull before push**: Avoid merge conflicts by staying up to date
6. **Review before commit**: Use `git diff` to check what you're committing
7. **Branch for features**: Keep main branch stable
8. **Test before commit**: Ensure quality checks pass (build loop does this automatically)

---

## Resources

- [Git Official Documentation](https://git-scm.com/doc)
- [GitHub Docs](https://docs.github.com)
- [Git Cheat Sheet (GitHub)](https://education.github.com/git-cheat-sheet-education.pdf)
- [GitHub CLI Documentation](https://cli.github.com/manual/)

---

## Next Steps

After setting up git workflow:
- Review WORKFLOW.md for template-specific workflow
- Run `./workflow.sh` to start the autonomous build process
- Check CLAUDE.md for instructions on commit automation in Phase 6
