# Security Policy

## Supported Versions

The `rails-agent-skills` catalog is a knowledge registry (Markdown skills, YAML frontmatter, shell hooks, and Ruby utility scripts). It ships no runtime service. Security fixes are applied only to the latest minor line.

| Version | Supported          |
| ------- | ------------------ |
| 7.0.x   | :white_check_mark: |
| < 7.0   | :x:                |

Version is sourced from `directory.json` at the repository root.

## Reporting a Vulnerability

Report security issues **privately** — do not open a public issue.

- **Preferred:** use GitHub Security Advisories (`Security` tab → `Report a vulnerability`).
- **Alternative:** email the maintainer at the address listed on the GitHub profile.

Please include:

- Affected file(s) and line numbers (e.g. `hooks/session-start:12`).
- A concrete reproduction or attack scenario.
- Affected version (from `directory.json`).

**Acknowledgement:** within 72 hours. **Status update:** within 7 days. **Disclosure:** target 30 days after a fix is released, coordinated with the reporter. If the report is declined, you will be told why.

## Scope

In scope:

- `hooks/` — the SessionStart hook executed by agent runtimes.
- `scripts/` — validation scripts (shell + Ruby).
- `.github/workflows/` — CI workflows.
- `directory.json`, `skills.sh.json` — registry integrity.

Out of scope (but documented for transparency):

- Skill content quality (handled by `skills/security-check/SKILL.md` and the review prompt at `.github/review-prompt.md`).

## Data Flow Disclosure

No automation in this repository currently sends repository content to a third-party LLM provider. Any AI review integration added later must be documented here before it is enabled.

## Credential Handling

No credentials, tokens, or API keys are stored in the repository. The `.gitignore` excludes `report.json` and `review-result.txt` artifacts.
