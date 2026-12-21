# Rails Agent Skills

Instructions that teach a coding agent (Claude Code, Codex, Cursor, Cline and others) to work in a Rails app the way your team does: house conventions over generic Rails, one service result contract, one RSpec style, and one review severity scale.

Each skill is a Markdown file. The agent reads a skill's short description and loads the full instructions only when the task matches.

The skills target Rails 8.1 and Ruby 3.4/4.0. Version-specific idioms are gated on the app's `Gemfile.lock`, so older apps get the right syntax.

## How the packs fit together

| Pack | What it adds |
|---|---|
| [agnostic-planning-skills](https://github.com/igmarin/agnostic-planning-skills) | The workflow: `intake` (acceptance criteria), `heads-down` (test-first loop), `ship-gate` (tests, lint, review, draft PR). |
| [ruby-core-skills](https://github.com/igmarin/ruby-core-skills) | Plain-Ruby patterns: `ruby-baseline`, `create-service-object`, `integrate-api-client`, `model-domain`. |
| rails-agent-skills (this repo) | `rails-baseline`, loaded whenever Rails code is touched, plus on-demand cards. |

```mermaid
flowchart LR
  intake["intake<br/>AC1..ACn"] --> heads["heads-down<br/>failing spec, smallest change"]
  heads --> ship["ship-gate<br/>tests, lint, review, draft PR"]
  base["rails-baseline"] -. loads with .-> heads
  base -. loads with .-> ship
  ship -. "diff touches migrations,<br/>auth, jobs" .-> cards["on-demand cards"]
```

The `ruby-rails` profile installs the three packs together.

## Install

### Option 1: the `ruby-rails` profile (recommended)

```sh
git clone https://github.com/igmarin/agnostic-planning-skills.git
cd agnostic-planning-skills
bash scripts/setup-profile.sh ruby-rails
```

It clones or updates the sibling repos next to it, then installs the profile into `~/.agents/skills`. Run it again to update. It stops before changing anything if a sibling checkout has uncommitted work. Claude Code users then run `bash scripts/link-claude-skills.sh` from the same checkout.

### Option 2: `npx skills`, without cloning

```sh
npx skills add igmarin/agnostic-planning-skills -g --skill '*' -a claude-code codex -y
npx skills add igmarin/ruby-core-skills -g --skill '*' -a claude-code codex -y
npx skills add igmarin/rails-agent-skills -g --skill '*' -a claude-code codex -y
```

Replace `'*'` with a name, for example `--skill security-check`, to install one skill. `npx skills update -g` refreshes installed skills but never adds new ones.

## Skills

| Skill | Loads when |
|---|---|
| `rails-baseline` | Any code change or review in a Rails app or engine. Reads `Gemfile.lock`, linter config, schema and one neighbor per layer; sets the service contract, spec style, review severities and checks. |
| `review-migration` | `db/migrate` changes: schema and backfill in separate steps, safe `NOT NULL`, concurrent indexes. |
| `security-check` | Auth, params, redirects, uploads, secrets, seeds, dynamic constants. Runs Brakeman and bundler-audit. |
| `implement-authorization` | Pundit, CanCanCan or policy objects; denied-path specs per role. |
| `implement-background-job` | Active Job on Solid Queue or Sidekiq: idempotency, retries, Rails 8.1 continuations. |
| `implement-hotwire` | Turbo Frames, Turbo Streams and Stimulus, with a no-JavaScript fallback. |
| `optimize-performance` | N+1s, slow queries, caching and `EXPLAIN` plans, with a query-count regression spec. |
| `generate-api-collection` | A REST endpoint is added or changed: keeps the Postman v2.1 collection in sync. |
| `rails-engine` | Create, extract, test, document, review, upgrade or release an engine. |

## Repository layout

```text
skills/<name>/SKILL.md   one skill; optional references/, assets/ or EXAMPLES.md next to it
directory.json           registry of every skill path, plus removed names and their replacements
skills.sh.json           the groups used by installers
personal-evals/          evaluation scenarios, not loaded at runtime
scripts/                 validators and the local review wrapper
docs/                    maintainer docs
```

## Contributing

Run the checks before opening a pull request:

```sh
./scripts/validate-skills.sh          # registry, frontmatter, description length, removed skill names
./scripts/validate-evals.sh           # eval scenario metadata
ruby spec/eval_context_builder_spec.rb
npx -y markdownlint-cli2@0.24.2 '**/*.md'
```

- Start a new skill from [docs/skill-template.md](docs/skill-template.md), register it in `directory.json`, and add it to a group in `skills.sh.json`.
- A skill's `description` is one "Use when ..." sentence of at most 300 characters.
- Rails-specific rules belong here. Plain-Ruby patterns belong in ruby-core-skills.

## Migration

Version 9 removed 24 skills. `directory.json` (`deprecated_skills`) and [CHANGELOG.md](CHANGELOG.md) list each removed name and its replacement.

In `deprecated_skills`, `moved_to` is the pack that holds the replacement (`igmarin/<repo>`, this pack included), `new_name` is the replacement skill when its name differs, and `moved_to: null` means removed with no replacement.

## License

[MIT](LICENSE)
