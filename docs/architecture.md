# Architecture

Where a rule belongs, which files define the pack, and what each check reads. For maintainers; users start at the [README](../README.md).

## Which repo owns a rule

| Repo | Owns | Put a rule here when |
|---|---|---|
| rails-agent-skills (this repo) | `rails-baseline`, `rails-engine` and 7 focused cards | It only makes sense in a Rails app or engine. |
| [ruby-core-skills](https://github.com/igmarin/ruby-core-skills) | `ruby-baseline`, `create-service-object`, `integrate-api-client`, `model-domain` | It holds for plain Ruby. Link to it from here instead of copying it. |
| [agnostic-planning-skills](https://github.com/igmarin/agnostic-planning-skills) | `intake`, `heads-down`, `ship-gate`, planning skills and `profiles.json` | It is about process: AC, test loop, commits, review, PR. |

`rails-baseline` constrains code only. If a rule says when to commit, review or open a PR, it belongs in `heads-down` or `ship-gate`. The README shows [how the skills load](../README.md#how-the-skills-attach-to-the-workflow) from those two.

## Files that define the pack

| File | Role | Checked by |
|---|---|---|
| `skills/<name>/SKILL.md` | The skill. Frontmatter needs `name` (equal to the directory name), `type` and `description`. | `scripts/validate-skills.sh` |
| `directory.json` | Registry: `skills` maps each name to its path; `deprecated_skills` maps each removed name to its replacement. `version` is the pack version. | `scripts/validate-skills.sh` |
| `skills.sh.json` | Installer groups. Every name in it must be in `directory.json`. | `scripts/validate-skills.sh` |
| `personal-evals/<scenario>/` | `task.md`, `criteria.json` (scores total 100) and `metadata.json` (needs `id` equal to the directory name, `target_type`, `target_name`, `context_mode` and `requires_companion_resources`). | `scripts/validate-evals.sh` |
| `scripts/eval_context_builder.rb` | Wraps one `SKILL.md` in XML for an evaluator. It never follows links or loads sibling files. | `spec/eval_context_builder_spec.rb` |

The `ruby-rails` profile in agnostic-planning-skills `profiles.json` lists this pack's skills by name. Add a new skill there too, or the profile does not install it.

## What `validate-skills.sh` enforces

- `directory.json` and `skills.sh.json` are valid JSON. Every registered path exists on disk, and every `SKILL.md` on disk is registered.
- Each description is at most 300 characters; a `SKILL.md` over 500 lines fails.
- No tracked `.md` or `.json` file names a removed skill. Removed names are the `deprecated_skills` keys (minus the three still live in ruby-core-skills) plus a fixed list of removed sibling-pack names in the script. `CHANGELOG.md`, the `deprecated_skills` keys and Claude Code's built-in `/code-review` command are exempt. Write about removed skills in `CHANGELOG.md` only.

## Required rules stay in `SKILL.md`

An agent may never open `references/`, `EXAMPLES.md` or other files next to a skill, and the eval context builder does not include them. Every rule the agent must follow goes in `SKILL.md`. Linked files hold optional examples and long checklists.
