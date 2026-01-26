# Non-Code Projects Guide

This template isn't just for software development! It works equally well for documentation, research, content creation, and data analysis projects.

## Table of Contents

- [Overview](#overview)
- [Supported Project Types](#supported-project-types)
- [How It Works](#how-it-works)
- [Phase Adaptations](#phase-adaptations)
- [Examples](#examples)
- [Quality Checks](#quality-checks)
- [Best Practices](#best-practices)

## Overview

The autonomous workflow template applies to **any project with well-defined deliverables**:

- **Code Projects**: Web apps, APIs, CLIs, libraries
- **Documentation Projects**: User guides, API docs, tutorials, wikis
- **Research Projects**: Data analysis, academic research, market research
- **Content Projects**: Blog posts, articles, ebooks, course materials

The key is that your project has:
1. Clear outcomes (deliverables)
2. Decomposable work (can be broken into stories)
3. Measurable completion (acceptance criteria)

## Supported Project Types

### Documentation Projects

**Use case:** Technical documentation, user guides, API references, wikis

**Tech stack:** Select option 5 "Documentation" during workflow setup

**Deliverables:**
- Markdown files (.md)
- HTML documentation sites
- PDF guides
- README files
- Knowledge bases

**Quality checks:**
```json
"qualityChecks": [
  "bash -c \"[ -f README.md ] && echo \\\"README exists\\\" || exit 1\"",
  "bash -c \"[ -d docs ] && echo \\\"docs directory exists\\\" || exit 1\""
]
```

**Example user stories:**
- US-001: Create README with installation instructions
- US-002: Write API reference documentation
- US-003: Add troubleshooting guide with common errors
- US-004: Create quickstart tutorial with code examples

### Research/Data Analysis Projects

**Use case:** Academic research, data analysis, market research, exploratory studies

**Tech stack:** Select option 6 "Research/Data Analysis" during workflow setup

**Deliverables:**
- Jupyter notebooks (.ipynb)
- Research reports (markdown, PDF)
- Data visualizations
- Analysis scripts
- Datasets and findings

**Quality checks:**
```json
"qualityChecks": [
  "bash -c \"echo \\\"No quality checks for research projects\\\"\""
]
```

Research is exploratory, so we use minimal quality checks. You can add custom checks for:
- Data validation (required files exist)
- Report completeness (all sections present)
- Reproducibility (analysis can re-run)

**Example user stories:**
- US-001: Load and clean dataset from CSV
- US-002: Perform exploratory data analysis
- US-003: Create visualizations for key findings
- US-004: Write analysis report with methodology and conclusions

### Content Creation Projects

**Use case:** Blog series, ebook, course materials, marketing content

**Tech stack:** Select option 5 "Documentation" or 7 "Other/Agnostic"

**Deliverables:**
- Markdown content
- HTML/CSS for presentation
- Images and media
- Table of contents, index

**Example user stories:**
- US-001: Outline ebook structure with chapter topics
- US-002: Write Chapter 1: Introduction
- US-003: Create diagrams and illustrations
- US-004: Add code examples and syntax highlighting

## How It Works

The 6-phase workflow adapts naturally to non-code projects:

```
Phase 1: Discovery Interview → Define deliverables and goals
Phase 2: Generate PRD        → Break into deliverable sections/tasks
Phase 3: Architecture        → Plan structure, outline, methodology
Phase 4: Edge Cases          → Completeness checks, dependencies
Phase 5: Quality Validation  → Review stories for clarity
Phase 6: Build               → Autonomous creation of deliverables
```

The Ralph autonomous loop works the same way, but instead of writing code, it:
- Writes documentation sections
- Analyzes data and creates visualizations
- Generates content following outlines
- Creates markdown files, reports, notebooks

## Phase Adaptations

### Phase 1: Discovery Interview

**For code projects:** Features, users, tech requirements

**For non-code projects:** Deliverables, audience, format requirements

**Example questions:**
- What deliverables do you need? (documentation, reports, content)
- Who is the audience?
- What format? (markdown, PDF, HTML, notebooks)
- What sections or chapters?
- Any templates or style guides to follow?

### Phase 2: Generate PRD

**For code projects:** User stories for features

**For non-code projects:** User stories for deliverable sections

**Example PRD structure:**

```markdown
## User Stories

### US-001: Create Project Overview
**Priority:** High
**Description:** Write comprehensive project overview section
**Acceptance Criteria:**
- Explains project purpose and goals
- Lists key deliverables
- Defines target audience
- Saved to docs/overview.md

### US-002: Document Installation Process
**Priority:** High
**Description:** Step-by-step installation guide
**Acceptance Criteria:**
- Covers all major platforms (macOS, Linux, Windows)
- Includes prerequisite software
- Troubleshooting section for common errors
- Saved to docs/installation.md
```

### Phase 3: Architecture Planning

**For code projects:** System architecture, components, data flow

**For non-code projects:** Document structure, content hierarchy, research methodology

**Example architecture for documentation:**

```markdown
## Documentation Structure

docs/
  ├── README.md              # Landing page
  ├── getting-started.md     # Quickstart guide
  ├── installation.md        # Installation instructions
  ├── user-guide/            # User documentation
  │   ├── basic-usage.md
  │   ├── advanced-features.md
  │   └── configuration.md
  ├── api-reference/         # API docs
  │   ├── overview.md
  │   ├── authentication.md
  │   └── endpoints.md
  └── troubleshooting.md     # Common issues

## Style Guide
- Use present tense
- Code examples for every feature
- Screenshots for UI elements
- Cross-reference related sections
```

**Example architecture for research:**

```markdown
## Research Methodology

1. Data Collection
   - Sources: API, CSV exports
   - Time period: Last 12 months
   - Sample size: 10,000 records

2. Data Cleaning
   - Remove duplicates
   - Handle missing values
   - Normalize formats

3. Analysis Steps
   - Exploratory data analysis
   - Statistical tests
   - Visualization creation

4. Report Structure
   - Executive summary
   - Methodology
   - Findings
   - Recommendations
   - Appendices (raw data, code)
```

### Phase 4: Edge Case Analysis

**For code projects:** Error handling, validation, edge cases

**For non-code projects:** Completeness checks, missing sections, dependencies

**Example edge cases for documentation:**
- What if a section references code that doesn't exist yet?
- What if API endpoints change?
- What if user has older version of software?
- What if screenshots become outdated?

**Example edge cases for research:**
- What if dataset is missing values?
- What if statistical assumptions are violated?
- What if results are inconclusive?
- What if data source becomes unavailable?

### Phase 5: Story Quality Validation

**Same for all projects:** Validate user stories have clear outcomes and acceptance criteria

### Phase 6: Build (Ralph Loop)

**For code projects:** Implements features, runs tests, commits code

**For non-code projects:** Creates deliverables, validates completeness, commits files

The Ralph loop follows the same pattern:
1. Pick highest priority incomplete story
2. Create the deliverable (write docs, analyze data, generate content)
3. Run quality checks (file exists, sections present, etc.)
4. Commit the changes
5. Update progress.txt with learnings
6. Repeat

## Examples

### Example 1: API Documentation Project

**Goal:** Create comprehensive API documentation for a REST API

**User Stories:**
- US-001: API overview and authentication
- US-002: List all endpoints with examples
- US-003: Document error codes and responses
- US-004: Add rate limiting and best practices
- US-005: Create quickstart tutorial

**Quality Checks:**
```json
"qualityChecks": [
  "bash -c \"[ -f docs/api-overview.md ] && echo 'Overview exists' || exit 1\"",
  "bash -c \"[ -f docs/endpoints.md ] && echo 'Endpoints documented' || exit 1\"",
  "bash -c \"grep -q 'Authentication' docs/api-overview.md && echo 'Auth documented' || exit 1\""
]
```

**Architecture:**
```
docs/
  api-overview.md      # Authentication, base URL, versioning
  endpoints.md         # Full endpoint reference
  errors.md            # Error codes and handling
  rate-limiting.md     # Limits and best practices
  quickstart.md        # Tutorial for first API call
```

### Example 2: Data Analysis Research Project

**Goal:** Analyze customer churn data and create recommendations report

**User Stories:**
- US-001: Load and clean customer data
- US-002: Exploratory data analysis
- US-003: Identify churn patterns and correlations
- US-004: Build predictive model
- US-005: Create visualizations
- US-006: Write executive summary and recommendations

**Quality Checks:**
```json
"qualityChecks": [
  "bash -c \"[ -f notebooks/data-cleaning.ipynb ] && echo 'Data cleaning notebook exists' || exit 1\"",
  "bash -c \"[ -f reports/findings.md ] && echo 'Findings report exists' || exit 1\""
]
```

**Architecture:**
```
data/
  raw/              # Original datasets
  processed/        # Cleaned data
notebooks/
  01-data-cleaning.ipynb
  02-exploratory-analysis.ipynb
  03-churn-prediction.ipynb
reports/
  methodology.md
  findings.md
  recommendations.md
visualizations/
  churn-by-segment.png
  feature-importance.png
```

### Example 3: Technical Tutorial Series

**Goal:** Create 10-part tutorial series teaching web development basics

**User Stories:**
- US-001: Outline all 10 tutorials with topics
- US-002: Write Tutorial 1 - HTML Basics
- US-003: Write Tutorial 2 - CSS Fundamentals
- US-004: Write Tutorial 3 - JavaScript Introduction
- ... (continue for all 10)
- US-011: Create navigation and table of contents
- US-012: Add code examples and sandboxes

**Quality Checks:**
```json
"qualityChecks": [
  "bash -c \"find tutorials -name '*.md' | wc -l | grep -q '10' && echo '10 tutorials exist' || exit 1\"",
  "bash -c \"[ -f tutorials/README.md ] && echo 'Navigation exists' || exit 1\""
]
```

## Quality Checks

### Minimal Checks for Non-Code Projects

Since non-code projects don't have code to typecheck or test, quality checks focus on **deliverable existence and completeness**:

**File existence checks:**
```bash
"bash -c \"[ -f docs/README.md ] && echo 'README exists' || exit 1\""
```

**Directory structure checks:**
```bash
"bash -c \"[ -d docs/api-reference ] && echo 'API docs directory exists' || exit 1\""
```

**Content presence checks:**
```bash
"bash -c \"grep -q 'Introduction' docs/README.md && echo 'Introduction section present' || exit 1\""
```

**File count checks:**
```bash
"bash -c \"find tutorials -name '*.md' | wc -l | grep -q '10' && echo '10 tutorials exist' || exit 1\""
```

### Optional Quality Checks

You can add more sophisticated checks:

**Markdown linting:**
```json
"qualityChecks": [
  "markdownlint docs/**/*.md"
]
```

**Spell checking:**
```json
"qualityChecks": [
  "cspell docs/**/*.md"
]
```

**Link validation:**
```json
"qualityChecks": [
  "markdown-link-check docs/**/*.md"
]
```

**Notebook execution (reproducibility):**
```json
"qualityChecks": [
  "jupyter nbconvert --to notebook --execute notebooks/*.ipynb"
]
```

### No Quality Checks (Research)

For exploratory research, you might skip quality checks entirely:

```json
"qualityChecks": [
  "bash -c \"echo 'No quality checks for exploratory research'\""
]
```

This is fine! The goal is iteration and discovery, not deterministic outcomes.

## Best Practices

### 1. Define Clear Deliverables

**Good user story:**
```markdown
### US-001: Write Installation Guide
**Description:** Complete installation documentation
**Acceptance Criteria:**
- Covers macOS, Linux, Windows
- Includes prerequisites section
- Has troubleshooting subsection
- Saved to docs/installation.md
- 500-800 words
```

**Bad user story:**
```markdown
### US-001: Write some docs
**Description:** Documentation
**Acceptance Criteria:**
- Write documentation
```

### 2. Use Measurable Acceptance Criteria

For documentation:
- File exists at specific path
- Contains required sections
- Minimum/maximum word count
- Code examples included
- Screenshots present

For research:
- Dataset loaded successfully
- Analysis notebook executes without errors
- Visualizations saved to specific directory
- Report contains all required sections

### 3. Order Stories Logically

**Documentation:** Overview → Installation → Usage → Advanced → Troubleshooting

**Research:** Data Collection → Cleaning → Exploration → Analysis → Reporting

**Content:** Outline → Individual sections → Review → Polish

### 4. Keep Stories Small

Break large deliverables into sections:

Instead of:
- US-001: Write complete user guide (too big)

Do this:
- US-001: Write user guide outline
- US-002: Write "Getting Started" section
- US-003: Write "Basic Features" section
- US-004: Write "Advanced Features" section

### 5. Use Dependencies

Mark dependencies when one deliverable depends on another:

```json
{
  "id": "US-003",
  "title": "Write API Examples",
  "dependencies": ["US-001", "US-002"],
  ...
}
```

This ensures:
- US-001 (API overview) completes first
- US-002 (Endpoint reference) completes second
- US-003 (Examples using those endpoints) completes last

### 6. Capture Learnings

The template's learning system works for non-code projects too:

**progress.txt learnings for documentation:**
```markdown
## [US-002] - Write Installation Guide
**Learnings:**
- Screenshots need to be at least 1200px wide for clarity
- Use numbered lists for sequential steps
- Include "Expected output" sections after commands
- Cross-reference troubleshooting section for common errors
```

**progress.txt learnings for research:**
```markdown
## [US-003] - Analyze Customer Churn
**Learnings:**
- Pandas groupby() more efficient than iterating rows
- Visualization library: seaborn better than matplotlib for this dataset
- Missing value strategy: forward-fill for time series data
- Statistical test used: Chi-square for categorical relationships
```

### 7. Customize Quality Checks

Start minimal, add checks as needed:

**Phase 1:** No quality checks
```json
"qualityChecks": ["bash -c \"echo 'No checks yet'\""]
```

**Phase 2:** Add file existence
```json
"qualityChecks": [
  "bash -c \"[ -f docs/README.md ] || exit 1\""
]
```

**Phase 3:** Add content checks
```json
"qualityChecks": [
  "bash -c \"[ -f docs/README.md ] || exit 1\"",
  "bash -c \"grep -q 'Installation' docs/README.md || exit 1\""
]
```

**Phase 4:** Add linting
```json
"qualityChecks": [
  "bash -c \"[ -f docs/README.md ] || exit 1\"",
  "bash -c \"grep -q 'Installation' docs/README.md || exit 1\"",
  "markdownlint docs/**/*.md"
]
```

## Troubleshooting

### Ralph Loop Failing Quality Checks

**Problem:** Quality check fails because file doesn't exist yet

**Solution:** Check acceptance criteria match quality checks. If story creates `docs/api.md`, quality check should verify `docs/api.md` exists.

**Problem:** Content check fails (grep for section name)

**Solution:** Be specific in acceptance criteria. If story requires "Installation" section, criteria should say "Contains ## Installation heading"

### Stories Not Granular Enough

**Problem:** Story "Write entire user guide" is too large for one iteration

**Solution:** Break into smaller stories by section or chapter. Each story should be completable in 1-2 iterations.

### Quality Checks Too Strict

**Problem:** Research project failures because outcomes are unpredictable

**Solution:** Use minimal quality checks for exploratory work. Just verify files exist, not their content.

## Summary

Non-code projects work great with this template:

1. ✅ **Select appropriate tech stack** (Documentation or Research)
2. ✅ **Define clear deliverables** (docs, reports, content)
3. ✅ **Break into small stories** (one section/analysis per story)
4. ✅ **Use minimal quality checks** (file existence, completeness)
5. ✅ **Let Ralph loop create deliverables** autonomously
6. ✅ **Capture learnings** just like code projects

The workflow is the same - the outputs are just different!
