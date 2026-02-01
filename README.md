# Claude Build Workflow

Transform product ideas into working code through systematic planning and autonomous building. A complete workflow from discovery to deployment with quality gates and continuous learning.

Inspired by [claude-build-workflow](https://github.com/rohunj/claude-build-workflow) and [ralph](https://github.com/snarktank/ralph), adapted for Claude Code.

## Quick Start

```bash
# One-time setup
./one-time-setup.sh

# Run the full workflow
./workflow.sh
```

That's it! The workflow guides you from idea to working code in 6 phases.

## Features

- **🎯 Full Workflow** - Discovery → PRD → Architecture → Edge Cases → Validation → Build
- **🤖 Autonomous Building** - Ralph loop implements stories unattended with quality gates
- **🔄 Self-Updating** - Captures learnings and improves skills over time (Claudeception)
- **✅ Auto Quality Checks** - Linting, type checking, tests configured for your tech stack
- **📚 Rich Skills** - Includes Agent-Browser, Compound-Engineering, React best practices
- **📄 Non-Code Projects** - Works for documentation, research, and content creation

## Documentation

- **[GUIDE.md](GUIDE.md)** - Complete workflow guide with phase-by-phase instructions
- **[CLAUDE.md](CLAUDE.md)** - Agent instructions for autonomous building (Phase 6)
- **[skills/README.md](skills/README.md)** - Available skills and capabilities
- **[docs/NON-CODE-PROJECTS.md](docs/NON-CODE-PROJECTS.md)** - Using template for docs and research
- **[docs/FAQ.md](docs/FAQ.md)** - Frequently asked questions

## How It Works

The workflow transforms ideas into code through six structured phases:

```
Phase 1: Discovery Interview → Phase 2: PRD Generation →
Phase 3: Architecture → Phase 4: Edge Cases →
Phase 5: Validation → Phase 6: Autonomous Build (Ralph)
```

Phases 1-5 are interactive (1-3 hours). Phase 6 runs autonomously (unattended).

See [GUIDE.md](GUIDE.md) for detailed documentation.

## Credits

This workflow combines concepts from:
- [claude-build-workflow](https://github.com/rohunj/claude-build-workflow) - Discovery, PRD, and edge case analysis
- [ralph](https://github.com/snarktank/ralph) - Autonomous build loop pattern

Adapted and integrated for Claude Code.
