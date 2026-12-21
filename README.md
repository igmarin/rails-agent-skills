# Rails Agent Skills

Skills that tell a coding agent (Claude Code, Codex, Cursor, Cline and others) how to write, test and review code in your Rails app or engine.

Install them with the `ruby-rails` profile from [agnostic-planning-skills](https://github.com/igmarin/agnostic-planning-skills):

```sh
git clone https://github.com/igmarin/agnostic-planning-skills.git
cd agnostic-planning-skills
bash scripts/setup-profile.sh ruby-rails
```

## What is in the pack

9 skills: `rails-baseline`, `rails-engine` and 7 on-demand cards. Each one is a `SKILL.md` file. The agent reads each skill's one-sentence description and loads the full file only when the task matches.

| Skill | Loads when | What it adds |
|---|---|---|
| `rails-baseline` | Code is written, tested or reviewed and the nearest `Gemfile.lock` or gemspec has `rails` or `railties`. Not for questions, docs-only or CI-only changes. | Reads `Gemfile.lock`, linter config, schema and one sibling file per layer. Sets the service result contract, the RSpec style, the review severity scale (Critical, High, Medium, Low) and the check command (`bin/ci`, else `bundle exec rspec`). |
| `rails-engine` | An engine or a gem with a Railtie is created, extracted, tested, documented, reviewed, upgraded or released. | Host contract, `isolate_namespace`, dummy-app boot check, idempotent install generator, gemspec bounds equal to the CI matrix. Asks before `gem push`. |
| `review-migration` | A diff touches `db/migrate`, or a schema change, rename, index, backfill or `NOT NULL` is planned. | Schema and backfill in separate steps, safe `NOT NULL`, concurrent indexes. |
| `security-check` | A diff touches authentication, authorization, params, redirects, uploads, secrets, seeds or dynamic constants. | Runs Brakeman and bundler-audit. Looks for XSS, CSRF, SQL injection, IDOR, mass assignment and leaked credentials. |
| `implement-authorization` | Pundit, CanCanCan or plain policy objects are added or reviewed. | Policy scopes, denied-access handling, denied-path specs per role. |
| `implement-background-job` | An Active Job, Sidekiq or Solid Queue job, a `perform_later` call or a recurring job changes. | Idempotency, retry and discard rules, Rails 8.1 continuations (`ActiveJob::Continuable`). |
| `implement-hotwire` | Turbo Frames, Turbo Streams, broadcasts, morphing or Stimulus controllers change. | Plain HTML first; the feature must still work with JavaScript off. |
| `optimize-performance` | An endpoint or query is slow, or the task mentions N+1, caching, counter caches, indexes or `EXPLAIN`. | Fix plus a query-count regression spec. |
| `generate-api-collection` | A REST endpoint is added or changed. | Keeps one Postman v2.1 collection per app or engine in sync with the routes. |

Examples use Rails 8 idioms. `rails-baseline` gates each newer idiom (`params.expect`, `:unprocessable_content`, `ActiveJob::Continuable`) on the versions in `Gemfile.lock`, or on the lowest Rails the gemspec allows when no lock is committed, so older apps get the older syntax. The app's own config (`.rubocop.yml`, `.standard.yml`, `AGENTS.md`) wins over the baseline.

## How the skills attach to the workflow

The workflow itself (`intake`, then `heads-down`, then `ship-gate`) lives in agnostic-planning-skills; its [README](https://github.com/igmarin/agnostic-planning-skills#workflow) describes it. This pack only supplies the Rails rules those skills load:

```mermaid
flowchart TD
  hd["heads-down"]
  sg["ship-gate"]
  rb["rails-baseline"]
  re["rails-engine"]
  rm["review-migration"]
  sc["security-check"]
  bj["implement-background-job"]
  other["implement-authorization, implement-hotwire, optimize-performance, generate-api-collection"]
  hd -- "railties in Gemfile.lock, or rails in Gemfile or gemspec" --> rb
  hd -- "gemspec depends on rails, or lib/**/railtie.rb exists" --> re
  sg -- "review mode: same markers, on the files the PR changes" --> rb
  sg -- "diff touches db/migrate/" --> rm
  sg -- "controllers, policies, params, uploads, credentials, ENV" --> sc
  sg -- "app/jobs/ or perform_later" --> bj
  rb -- "task touches their area" --> other
```

- `heads-down` picks the baseline from the marker file nearest the changed files (its Start table). The `rails-baseline` description says it loads with both `heads-down` and `ship-gate`; in review mode `ship-gate` applies the same Start table to the files the PR changes.
- `ship-gate` loads three cards from the diff paths. The `rails-baseline` "On-demand cards" section lists a trigger for all 7 cards and for `rails-engine`, so the other four cards load when the task touches their area, or when their own description matches the request.
- `intake` takes the spec layer for each acceptance criterion from the boundary table in `rails-baseline` section 4 (Specs).

## Install

The profile command at the top clones or updates the sibling repos next to `agnostic-planning-skills`, then installs this pack, ruby-core-skills and the 9 foundation skills from agnostic-planning-skills (the workflow plus planning skills) into `~/.agents/skills`. Run it again to update. Claude Code reads `~/.claude/skills`, so Claude Code users then run `bash scripts/link-claude-skills.sh` from the same checkout.

Without cloning, install the three packs with `npx skills`:

```sh
npx skills add igmarin/agnostic-planning-skills -g --skill '*' -a claude-code codex -y
npx skills add igmarin/ruby-core-skills -g --skill '*' -a claude-code codex -y
npx skills add igmarin/rails-agent-skills -g --skill '*' -a claude-code codex -y
```

Replace `'*'` with one name, for example `--skill security-check`, to install a single skill. The [agnostic-planning-skills README](https://github.com/igmarin/agnostic-planning-skills#install) covers agent IDs, switching profiles and removing old skills.

## Upgrading from 8.x

Version 9.0.0 cut the pack from 31 skills to 9. It removed 24 skills: the process rules moved to `heads-down` and `ship-gate`, and the Rails rules were merged into `rails-baseline`, `rails-engine` and `security-check`, and one was dropped with no replacement. [CHANGELOG.md](CHANGELOG.md) has the full table.

To look up a removed name, read its entry in `directory.json`:

```sh
jq '.deprecated_skills["<old-name>"]' directory.json
```

- `moved_to` is the pack that holds the replacement (`igmarin/<repo>`, this pack included). `null` means removed with no replacement.
- `new_name` is the replacement skill when its name differs.
- `message` says in one line what to use instead.

`rails-baseline` and `rails-engine` are new in 9.0.0. `npx skills update -g` refreshes installed skills but never adds new ones, so run the profile setup or `npx skills add` again.

## Repository layout

```text
skills/<name>/SKILL.md   one skill; optional references/, assets/ or EXAMPLES.md next to it
directory.json           registry of skill paths, plus removed names and their replacements
skills.sh.json           installer groups: Baseline, On-demand cards, Engines
personal-evals/          eval scenarios (task, rubric, metadata); not loaded at runtime
scripts/                 validators, the eval context builder and the local ocr review wrapper
spec/                    specs for the eval context builder
docs/                    maintainer docs
```

## Contributing

Run what CI runs (`.github/workflows/ci.yml`) before opening a pull request:

```sh
./scripts/validate-skills.sh          # registry, frontmatter, description length, skills.sh.json, removed skill names
./scripts/validate-evals.sh           # eval scenario files and rubric totals
ruby spec/eval_context_builder_spec.rb
npx -y markdownlint-cli2@0.24.2 '**/*.md'
```

- Start a new skill from [docs/skill-template.md](docs/skill-template.md), register it in `directory.json` and add it to a group in `skills.sh.json`. To ship it in the `ruby-rails` profile, add it to `profiles.json` in agnostic-planning-skills.
- A skill's `description` is one "Use when ..." sentence of at most 300 characters.
- Rails-specific rules belong here, plain-Ruby patterns in ruby-core-skills, process rules in agnostic-planning-skills. [docs/](docs/README.md) has the authoring rules.

## License

[MIT](LICENSE)
