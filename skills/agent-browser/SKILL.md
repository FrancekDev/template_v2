# Agent-Browser Skill

## What Is It?

The Agent-Browser skill provides browser automation capabilities for Claude Code, enabling AI-assisted web testing, verification, and interaction. This skill allows Claude to control a web browser, navigate pages, interact with elements, and verify functionality—all through natural language instructions.

## Why Use It?

Browser automation is essential for:
- **Frontend Development**: Test UI changes without manual clicking
- **QA and Testing**: Verify user flows, forms, and interactive features
- **Web Scraping**: Extract information from websites programmatically
- **E2E Testing**: Validate complete user journeys from start to finish
- **Bug Reproduction**: Capture and document browser-based issues

Traditional browser automation (like Playwright or Selenium) requires writing test scripts. Agent-Browser skills let you describe what you want to test in plain English, and Claude handles the automation.

## Available Implementations

There are two main browser automation skills available for Claude Code:

### 1. Dev-Browser (by SawyerHood)

**Best for**: Development and testing workflows with persistent browser state

**Key Features**:
- Persistent browser pages across multiple interactions
- Navigate once, interact across separate scripts
- LLM-friendly DOM snapshots optimized for AI interpretation
- Full script execution when possible, step-by-step when exploring
- Optional Chrome extension for enhanced control

**Installation**:
```bash
/plugin marketplace add sawyerhood/dev-browser
/plugin install dev-browser@sawyerhood/dev-browser
```
Restart Claude Code after installation.

**Performance**: ~4 minutes per task, $0.88 cost, 100% success rate on benchmarks

### 2. Agent-Browse (by Browserbase)

**Best for**: Context-efficient natural language browser interactions

**Key Features**:
- Powered by Stagehand AI automation framework
- Accepts conversational instructions instead of code
- Significantly more context-efficient than Playwright
- Seamless Claude Code integration
- Natural language processing for browser actions

**Installation**:
```bash
/plugin marketplace add browserbase/agent-browse
/plugin install agent-browse@browserbase
```
Set API key: `export ANTHROPIC_API_KEY="your-api-key"`

**Requirements**: Chrome browser installed

## When to Use This Skill

Use Agent-Browser when you need to:

1. **Verify Frontend Changes**
   - "Test the new signup flow on localhost:3000"
   - "Check if the dark mode toggle works correctly"

2. **Debug UI Issues**
   - "Go to the dashboard and figure out why the save button isn't working"
   - "Reproduce the bug where the form doesn't submit"

3. **Extract Web Information**
   - "Go to Hacker News, get the top post comments, and summarize them"
   - "Check the latest release notes on the project's GitHub page"

4. **Test User Flows**
   - "Complete the checkout process and verify the confirmation email is sent"
   - "Test the login flow with invalid credentials and check error messages"

5. **Automated Tasks**
   - "Order me a pizza, you're already signed in on Doordash"
   - "Fill out this form with test data and submit it"

## How to Use It

### Basic Usage Pattern

1. **Install the plugin** (see installation steps above)
2. **Start Claude Code** in your project directory
3. **Issue natural language commands**:

```
Claude, open localhost:3000 and verify the signup flow works
```

```
Test the settings page and check if all toggles respond correctly
```

### Example Interactions

#### Example 1: Testing a Login Flow

**User**: "Open localhost:3000/login and test the login form with invalid credentials"

**Claude will**:
1. Launch browser and navigate to the URL
2. Find the login form fields
3. Enter invalid credentials
4. Submit the form
5. Check for error messages
6. Report findings

#### Example 2: Debugging a UI Issue

**User**: "Go to the dashboard at localhost:3000/dashboard and figure out why the 'Export Data' button isn't working"

**Claude will**:
1. Navigate to the dashboard
2. Locate the Export Data button
3. Inspect the button's properties and event handlers
4. Click the button and observe behavior
5. Check console errors
6. Provide diagnostic information and potential fixes

#### Example 3: Web Scraping

**User**: "Go to example.com/products and extract all product names and prices"

**Claude will**:
1. Navigate to the products page
2. Inspect the page structure
3. Extract product names and prices
4. Format the data as requested (JSON, CSV, etc.)

### Best Practices

1. **Be Specific About URLs**: Always provide complete URLs including protocol (http://localhost:3000, not just localhost:3000)

2. **Test Incrementally**: Break complex flows into smaller steps for better debugging

3. **Verify After Changes**: After making code changes, use agent-browser to verify the fix

4. **Use with CI/CD**: Integrate browser tests into your deployment pipeline

5. **Document Findings**: Ask Claude to save test results to files for future reference

## Integration with Template Workflow

### During Development (Phase 6)

When implementing user stories, use Agent-Browser to:
- Test each feature after implementation
- Verify acceptance criteria interactively
- Catch UI bugs before committing

### After Story Completion

Include browser testing in your quality checks:
```json
"qualityChecks": [
  "npm run test",
  "npm run lint",
  "claude-test-browser localhost:3000/signup"
]
```

### In Progress.txt Learnings

Document browser test findings:
```markdown
### Learnings for Future Iterations
- The signup form requires JavaScript to be enabled
- Button clicks must wait for API responses before proceeding
- Modal dialogs need explicit visibility checks before interaction
```

## Dependencies

### System Requirements

- **Node.js**: v18 or later (for dev-browser)
- **Chrome Browser**: Required for both implementations
- **Claude Code**: Latest version with plugin support

### Optional

- **Chrome Extension**: For enhanced dev-browser control
- **Browserbase API Key**: For agent-browse (if using advanced features)

## Troubleshooting

### Common Issues

**Browser doesn't launch**:
- Verify Chrome is installed: `which google-chrome` or `which chrome`
- Check plugin installation: `/plugin list`
- Restart Claude Code

**Elements not found**:
- Ensure page has fully loaded before interactions
- Check if elements are in iframes or shadow DOM
- Try more specific selectors or descriptions

**Timeouts**:
- Slow network connections may need longer wait times
- Some SPAs require waiting for JavaScript to render
- Consider splitting complex interactions into smaller steps

**API Key Errors** (agent-browse):
- Verify ANTHROPIC_API_KEY is set: `echo $ANTHROPIC_API_KEY`
- Check API key permissions in your Anthropic dashboard

## Advanced Usage

### Persistent Sessions (dev-browser)

Dev-browser maintains browser state, so you can:
```
1. "Log into the app at localhost:3000"
2. (Later) "Now go to the settings page" (still logged in)
3. (Later) "Change the theme to dark mode" (same session)
```

### Structured Data Extraction

```
"Go to the products page and extract all items as JSON with fields: name, price, inStock"
```

Claude will return:
```json
[
  {"name": "Widget A", "price": "$29.99", "inStock": true},
  {"name": "Widget B", "price": "$39.99", "inStock": false}
]
```

### Multi-Step Workflows

```
"Test the complete checkout flow:
1. Add 3 items to cart
2. Proceed to checkout
3. Fill shipping info with test data
4. Select standard shipping
5. Enter test credit card
6. Submit order
7. Verify confirmation page shows order number"
```

## Related Skills

- **Compound-Engineering**: Use with agent-browser for complex multi-step builds that require browser testing
- **Claudeception**: Capture learnings from browser testing patterns and failures

## Output Locations

Browser test results are typically:
- Displayed in Claude Code terminal
- Saved to test reports if configured
- Logged in progress.txt for future reference

## Resources

- [Dev-Browser GitHub](https://github.com/SawyerHood/dev-browser)
- [Agent-Browse GitHub](https://github.com/browserbase/agent-browse)
- [Claude Code Skills Documentation](https://code.claude.com/docs/en/skills)
- [Anthropic Skills Repository](https://github.com/anthropics/skills)

## Version History

- **v1.0** (2026-01-21): Initial integration with template, documented both dev-browser and agent-browse options
