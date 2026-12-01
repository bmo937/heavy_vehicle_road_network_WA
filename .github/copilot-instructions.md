# Repository guidance

- Inspect relevant code, tests, and documentation before changing behavior.
- Keep changes focused, preserve existing validation and architectural boundaries,
  and add or update tests for behavioral changes.
- Use the skills in `.github/skills/` for Flutter/Dart development, Main Roads
  data, Tandem Drive networks, and routing architecture when applicable.
- The Copilot setup-steps workflow prepares GitHub Actions-based coding-agent
  sessions after it is present on the default branch. Other environments,
  including cloud sandboxes, may not execute repository setup steps. Verify
  tool availability and clearly state when the active environment does not
  execute them; do not assume the workflow has run.
