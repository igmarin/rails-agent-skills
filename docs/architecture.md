# Repository boundaries

- `rails-agent-skills` owns Rails-specific rules: `rails-baseline` and the on-demand cards.
- `ruby-core-skills` owns plain-Ruby patterns (`ruby-baseline`, service objects, API clients, domain models).
- `agnostic-planning-skills` owns the workflow (`intake`, `heads-down`, `ship-gate`) and planning skills.

Install the `ruby-rails` profile to use this pack with its Ruby foundation. `heads-down` and `ship-gate` load `rails-baseline` when the repo has a `Gemfile` with Rails; the cards load when the diff touches their area.

## Repository map

- `skills/`: one `SKILL.md` per Rails capability. `directory.json` is the skill registry; `skills.sh.json` is the installer manifest.
- `docs/`: maintainer documentation.
- `scripts/`: validators and the local review wrapper.
- `personal-evals/`: evaluation fixtures, not runtime prompt content.

Every required rule belongs in its `SKILL.md`. Linked references are optional and are not auto-loaded by `scripts/eval_context_builder.rb`.
