# Plan

- Target outcome: A public GitHub repository that teammates can clone, install, and use to create docs/work-log task folders.
- Approach:
  1. Create standalone repo files from the portable subset of the existing harness.
  2. Add install/uninstall scripts and skill surfaces for Codex and Claude.
  3. Write a teammate-friendly README with install, quick start, agent usage, update, uninstall, and validation instructions.
  4. Validate scripts with bash syntax checks and a smoke test.
  5. Create the public GitHub repository under the user's personal GitHub account and push main.
- Expected change areas:
  - New local repository under development/agent-work-log-harness.
  - Public GitHub repository whatamelon/agent-work-log-harness.
- Validation strategy:
  - bash -n for shell scripts.
  - tests/smoke.sh to verify file creation and idempotence.
  - grep scan for obvious secret markers and machine-specific personal paths.
  - gh repo view after push.
- Rollback or risk notes:
  - Public repo creation is externally visible; user explicitly requested public distribution.
  - If a repo with this name exists, inspect before overwriting. No existing repo was found before creation.
