# Writing a skill

Rules for adding or changing a skill in this pack. Start a new one from [skill-template.md](skill-template.md).

## Scope

- One skill, one trigger, one outcome. If a new rule follows the same decision path as an existing skill, extend that skill instead.
- State Rails-specific rules only. For Ruby language rules, name the ruby-core-skills skill instead of copying its text.
- Process rules (when to test, commit, review or open a PR) live in `heads-down` and `ship-gate`, not here.

## Frontmatter

- `name` equals the directory name under `skills/`.
- `type` is required (`atomic` for every skill in this pack today).
- `description` is one "Use when ..." sentence of at most 300 characters. It names the task and the trigger the agent can see: a file path, a gem, a phrase the user says. Say what the skill is not for when a neighbor skill could match.

## Body

- Write the shortest procedure that finishes the task. Add a heading only when it makes a decision or step easier to find; no section is mandatory.
- Keep every required rule in `SKILL.md`. Put examples and long checklists in `references/`, `EXAMPLES.md` or a similar file, and link it with an instruction to read it only when needed. See [architecture.md](architecture.md#required-rules-stay-in-skillmd) for why.
- Ask for evidence (a failing then passing spec, a command and its output) only where the change alters behavior or carries real risk.
- Stop for the user only at the pause list in [AGENTS.md](../AGENTS.md): production data, secrets, deploy, gem push or release, force push, history rewrite, data-deleting migrations, irreversible actions.
- Keep an example only when it settles a real edge case or gives a pattern worth copying. No generic preambles, repeated contracts or output templates.

After a change, run the checks listed in the [README](../README.md#contributing).
