# Working Offline with the Template

This guide explains how to use the Universal Project Template in environments with limited or no network connectivity.

## Overview

The template is designed to work offline after initial setup. All core functionality operates locally, but some optional features require network access for initial download.

## What Works Offline

### Core Workflow (Always Available)
- ✅ All 6 workflow phases
- ✅ PRD generation and task management
- ✅ Ralph autonomous build loop
- ✅ Quality checks (if tools installed locally)
- ✅ Git operations
- ✅ Local skill execution
- ✅ Progress tracking and documentation

### Skills (After Initial Setup)
- ✅ Interview skill
- ✅ PRD generation skill
- ✅ Architecture planning skill
- ✅ Edge cases skill
- ✅ Story quality skill
- ✅ Claudeception skill (if Claude Code is available)
- ✅ Agent-browser skill (if dependencies installed)
- ✅ Compound-engineering skill
- ✅ React best practices skill (once cached)

## What Requires Network

### Initial Setup Only
- Cloning skill repositories from GitHub (one-time)
- Fetching React best practices from Vercel (one-time)
- Installing dependencies via npm/pip/etc. (one-time)

### Optional Features
- Claude API calls (for autonomous build loop)
- Checking for template updates
- Fetching new skills from external sources

## Working Offline: Best Practices

### 1. Complete Initial Setup While Online

Before going offline, run these commands while connected:

```bash
# Complete one-time setup
./one-time-setup.sh

# Fetch React best practices (creates cache)
./lib/fetch-react-best-practices.sh

# Install any project dependencies
npm install  # or pip install -r requirements.txt, etc.
```

This downloads and caches all external resources.

### 2. Verify Cached Resources

Check that caching is complete:

```bash
# Check skill cache
ls -la .skill-cache/

# Verify skills are installed
ls -la skills/

# Check React best practices cache
ls -la .skill-cache/react-best-practices-vercel.html
```

### 3. Use Cached Skills

All skills in the `skills/` directory work offline. The template automatically uses local copies.

### 4. Handle Network Failures Gracefully

If a script tries to fetch external resources and fails, you'll see:

**Interactive Prompts:**
```
✗ Unable to fetch from external source

Options:
  1) Retry fetching from network
  2) Provide local path to files
  3) Skip this resource (continue without it)
  4) Abort
```

**Recommended Actions:**
- Choose option 2 to provide a local path if you have files saved locally
- Choose option 3 to skip and continue with cached/existing resources
- Choose option 4 only if the resource is critical

## Offline Skill Integration

### Fetching Skills Offline

Use the `fetch-skill.sh` utility with local paths:

```bash
# Fetch from local directory instead of GitHub
./lib/fetch-skill.sh github /path/to/local/skill-repo my-skill

# The script will detect no network and prompt for local path
# Or provide local path directly when prompted
```

### Manual Skill Installation

You can manually install skills without the fetch utility:

```bash
# Create skill directory
mkdir -p skills/my-skill

# Copy skill files
cp -r /path/to/skill-files/* skills/my-skill/

# Ensure SKILL.md exists
ls skills/my-skill/SKILL.md
```

Required structure:
```
skills/my-skill/
└── SKILL.md  # Required skill documentation
```

## Offline React Best Practices

### Using Cached Version

The React best practices are cached in `.skill-cache/react-best-practices-vercel.html` after first fetch:

```bash
# Fetch while online (one-time)
./lib/fetch-react-best-practices.sh

# Subsequent runs use cache automatically when offline
```

### Providing Local Copy

If you have the Vercel guide saved locally:

```bash
# Run the fetch script
./lib/fetch-react-best-practices.sh

# When prompted for network failure:
# Choose option 3: "Provide path to local file"
# Enter: /path/to/saved/vercel-guide.html
```

## Troubleshooting Offline Issues

### "Unable to fetch" errors

**Symptom:** Scripts fail with network errors

**Solution:**
1. Check if resource is cached: `ls .skill-cache/`
2. Use cached version if available (scripts auto-fallback)
3. Provide local path when prompted
4. Skip non-critical resources

### Missing Dependencies

**Symptom:** Quality checks fail, tools not found

**Solution:**
1. Install tools while online: `npm install`, `pip install`, etc.
2. Verify installations: `which npm`, `which python3`, etc.
3. Update quality checks in `prd.json` if tools unavailable

### Claude API Unavailable

**Symptom:** Ralph build loop can't connect to Claude API

**Solution:**
- The autonomous build loop requires Claude API access
- Work on individual phases manually: `./phases/1-discover.sh`
- Use local development until API is available
- Resume autonomous build when connected

### Stale Cache

**Symptom:** Outdated documentation or examples

**Solution:**
```bash
# Clear skill cache while online
rm -rf .skill-cache/

# Re-fetch latest versions
./lib/fetch-skill.sh github <repo-url> <skill-name>
./lib/fetch-react-best-practices.sh
```

## Cache Management

### Cache Location

All external resources are cached in:
```
.skill-cache/
├── react-best-practices-vercel.html
├── my-skill/
└── ...
```

This directory is gitignored and safe to delete/refresh.

### Refreshing Cache

```bash
# Remove all cached data
rm -rf .skill-cache/

# Re-download while online
./lib/fetch-skill.sh ...
./lib/fetch-react-best-practices.sh
```

### Backup Cache for Offline Work

Before going offline for extended period:

```bash
# Create backup
tar -czf skill-cache-backup.tar.gz .skill-cache/

# Restore on another machine
tar -xzf skill-cache-backup.tar.gz
```

## Network Resilience Features

### Automatic Retry

All fetch scripts automatically retry 3 times with 2-second delays:

```bash
Attempting to fetch from GitHub (attempt 1/3)...
⚠ Fetch failed, retrying in 2 seconds...
Attempting to fetch from GitHub (attempt 2/3)...
✓ Successfully fetched
```

### Fallback to Cache

Scripts automatically fall back to cached versions:

```bash
⚠ No network connectivity detected
✓ Using cached version of react-best-practices
```

### Interactive Recovery

When automatic recovery fails, scripts prompt for manual action:

```bash
✗ Unable to fetch from external source

Options:
  1) Retry fetching from network
  2) Provide local path to files
  3) Skip this resource
  4) Abort
```

## Tips for Remote Development

### 1. Pre-Download Everything

Run full setup script while online:
```bash
./one-time-setup.sh
```

### 2. Keep Local Copies

Maintain local backups of:
- Skill repositories
- Documentation guides
- Dependency packages

### 3. Use Git Offline

All git operations work offline:
```bash
git add .
git commit -m "message"
# Push later when online
```

### 4. Work in Phases

Complete phases manually without Ralph loop if API unavailable:
```bash
./phases/1-discover.sh
./phases/2-prd.sh
# etc.
```

## Summary

The template is designed for offline resilience:
- ✅ Core workflow always available offline
- ✅ Automatic fallback to cached resources
- ✅ Interactive prompts for manual intervention
- ✅ Option to provide local paths
- ✅ Graceful degradation when network unavailable

**Best Practice:** Complete initial setup while online, then work offline confidently with cached resources.
