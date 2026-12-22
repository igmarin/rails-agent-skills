# Repository guidance

- `directory.json` is the registry. Keep each registered skill path valid.
- Do the work the user asked for and list other ideas as follow-ups.
- Use the `ruby-rails` profile with `ruby-core-skills`; the workflow skills (`intake`, `heads-down`, `ship-gate`) are in `agnostic-planning-skills`.
- Behavior changes need focused evidence. Reviews, docs, setup, and mechanical changes do not inherit a TDD gate.
- Pause only for production data, secrets, deploy, gem push or release, force push, history rewrite, data-deleting migrations, or irreversible actions.
- Keep Rails-specific rules here and Ruby language patterns in ruby-core-skills.
- Skill descriptions are one "Use when ..." sentence, at most 300 characters. No eval-grader wording (answer.md, mandatory output templates) and no blocking checkpoints beyond the pause list above.
- Run `scripts/validate-skills.sh` after registry changes.
