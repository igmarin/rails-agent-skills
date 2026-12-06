# Rails Agent Skills

Instructions that teach a coding agent (Claude Code, Codex, Cursor, Cline and others) how to work in a Rails app: ship a feature test-first, review a pull request, check a migration before it hits production, audit a controller for security holes, or maintain an engine.

Each skill is a Markdown file. The agent reads a skill's short description and loads the full instructions only when your request matches, so you stop pasting the same guidance into every session.

The skills target Rails 8.1 and Ruby 3.4/4.0. Most of them work on older apps too.

## How the packs fit together

This repo holds the Rails-specific skills. It is meant to be installed with two sibling packs:

| Pack | What it adds |
|---|---|
| [ruby-core-skills](https://github.com/igmarin/ruby-core-skills) | Plain-Ruby patterns: service objects, API clients, domain modeling, YARD docs, bug triage, and `code-workflow` for test-first changes, refactors and reviews. |
| [agnostic-planning-skills](https://github.com/igmarin/agnostic-planning-skills) | `work-router`, which picks the right skill when a request is vague, plus planning skills (PRDs, tickets, estimates). |

```mermaid
flowchart LR
  rails["<b>rails-agent-skills</b><br/>Rails features, reviews,<br/>migrations, security, engines"]
  core["<b>ruby-core-skills</b><br/>Ruby patterns,<br/>code-workflow"]
  plan["<b>agnostic-planning-skills</b><br/>work-router, planning"]
  rails -- builds on --> core -- builds on --> plan
```

The `ruby-rails` profile installs the three together.

## Install

### Option 1: the `ruby-rails` profile (recommended)

Clone the planning pack into the folder where you keep projects and run its setup script. It clones or updates the sibling repos next to it, then installs the profile into `~/.agents/skills`:

```sh
git clone https://github.com/igmarin/agnostic-planning-skills.git
cd agnostic-planning-skills
bash scripts/setup-profile.sh ruby-rails
```

Run the same command later to update. The script stops before changing anything if a sibling checkout has uncommitted work.

> **Claude Code users:** the script writes to `~/.agents/skills`, but Claude Code reads `~/.claude/skills`. Link the skills from the same checkout:
>
> ```sh
> bash scripts/link-claude-skills.sh
> ```
>
> It never overwrites your own copy of a skill or a working link to somewhere else; it tells you how to switch instead. A broken link (its target is gone) is replaced. Or use Option 2 with `-a claude-code`, which links the skills for you.

### Option 2: `npx skills`, without cloning

```sh
npx skills add igmarin/agnostic-planning-skills -g --skill '*' -a claude-code codex -y
npx skills add igmarin/ruby-core-skills -g --skill '*' -a claude-code codex -y
npx skills add igmarin/rails-agent-skills -g --skill '*' -a claude-code codex -y
```

- `-a` takes the agents you use, separated by spaces. For the full list of IDs, run `npx skills list --agent x`: the error message lists every valid agent.
- Replace `'*'` with a name, for example `--skill security-check`, to install a single skill.
- `npx skills update -g` refreshes installed skills but never adds new ones. Run `add` again when a new skill ships.

More detail, including switching profiles and removing skills an agent still lists: [profile setup guide](https://github.com/igmarin/agnostic-planning-skills/blob/main/docs/profile-migration.md).

## Using the skills

You don't call skills like commands. Describe the task the way you would to a colleague and the agent loads the skill that matches:

| You ask | Skill that picks it up |
|---|---|
| "Add a soft-delete flag to orders and hide deleted ones from the index." | `rails-feature` |
| "Review the changes on this branch." | `rails-review`, which adds `security-check` or `review-migration` only if the diff needs them |
| "Is this migration safe to run on the production `orders` table?" | `review-migration` |
| "Check `DocumentsController` for IDOR and mass assignment." | `security-check` |
| "This import job restarts from zero after every deploy. Fix it." | `implement-background-job` |
| "I just cloned this app. What do I need to run to get it working?" | `setup-environment` (gives you a runbook) |

```mermaid
flowchart TD
  ask["Your request"] --> clear{"Is the task clear?"}
  clear -- yes --> skill["Matching skill loads"]
  clear -- no --> router["work-router picks a skill"] --> skill
  skill --> kind{"Changes behavior?"}
  kind -- yes --> tdd["Failing spec, smallest change, run checks"]
  kind -- no --> other["Review, audit or runbook"]
  tdd --> risky{"Production data, auth,<br/>deploy or irreversible?"}
  other --> risky
  risky -- yes --> stop["Agent stops and asks you"]
  risky -- no --> done["Report: files changed, checks run"]
```

To force a specific skill, name it: "Use `review-migration` on `db/migrate/20261205_add_status_to_orders.rb`." When a request could go several ways, `work-router` picks one.

What to expect from the workflow skills:

- **Behavior changes are test-first.** `rails-feature` reads the surrounding code, writes a failing spec, makes the smallest change that passes, then runs the project's checks.
- **Reviews report findings, not checklists.** Each finding names the file and line, how it breaks, and what it costs. If there are none, the review says which checks it didn't run.
- **The agent stops and asks** before touching production data, security or authorization, deploys, or anything irreversible.

## Skills

### Workflows

Start here for everyday work. Each one hands off to a specialist skill when the task needs it.

| Skill | What it does |
|---|---|
| `rails-feature` | Ordinary behavior changes: read the neighbors, write a failing spec, make the smallest change, run the checks. |
| `rails-review` | Reviews a diff against its intent. Pulls in security, architecture or migration checks only when the diff touches them. |
| `rails-maintenance` | Setup, conventions, behavior-preserving refactors and engine upkeep, without forcing TDD where it doesn't apply. |

How `rails-review` pulls in specialists, only when the diff calls for them:

```mermaid
flowchart LR
  review["rails-review"] --> cr["code-review<br/>(always)"]
  review -. "auth, params, uploads, secrets" .-> sc["security-check"]
  review -. "new services, fat models" .-> ra["review-architecture"]
  review -. "db/migrate changes" .-> rm["review-migration"]
```

### Context and tests

| Skill | What it does |
|---|---|
| `load-context` | Reads schema, routes and nearby code before writing anything in an existing app. |
| `setup-environment` | Reads the app's config and gives you a step-by-step runbook to run yourself: Ruby version, Docker, env vars, database, test suite, `bin/ci`. The agent never runs the commands or reads your filled-in `.env`. |
| `plan-tests` | Picks the first failing spec for a change. |
| `write-tests` | Writes new RSpec specs or cleans up existing ones. |
| `test-service` | RSpec for service objects under `spec/services/`. |

### Web and APIs

| Skill | What it does |
|---|---|
| `implement-authorization` | Authorization with Pundit, CanCanCan or plain policy objects. |
| `implement-graphql` | graphql-ruby schemas, resolvers and mutations, with N+1 and auth checks. |
| `implement-hotwire` | Turbo Frames, Turbo Streams and Stimulus controllers. |
| `generate-api-collection` | A Postman collection (v2.1) for your REST endpoints. |
| `version-api` | API versioning: v1/v2 namespaces, deprecation and `Sunset` headers. |

### Operations

| Skill | What it does |
|---|---|
| `implement-background-job` | Active Job on Solid Queue or Sidekiq: idempotency, retries, and Rails 8.1 continuations for long jobs. |
| `review-migration` | Plans or reviews a migration for production: schema and backfill in separate steps, safe `NOT NULL`, indexes. |
| `security-check` | Audits for XSS, CSRF, SQL injection, IDOR, leaked secrets and auth bypass. Runs Brakeman and bundler-audit. |
| `optimize-performance` | N+1 queries, slow queries, caching and `EXPLAIN` plans. |
| `seed-database` | Chooses between seeds, fixtures and factories for dev and test data. |

### Engines

| Skill | What it does |
|---|---|
| `create-engine` | Scaffolds a new Rails engine. |
| `create-engine-installer` | Writes the engine's install generator (migrations, initializer). |
| `extract-engine` | Moves a feature out of the host app into an engine. |
| `test-engine` | Dummy-app setup and engine specs. |
| `document-engine` | README, install and configuration docs for an engine. |
| `review-engine` | Reviews isolation, public API and what the engine expects from the host. |
| `release-engine` | Versioned release: SemVer, changelog, upgrade notes. |
| `upgrade-engine` | Checks an engine across Rails versions: Zeitwerk, gemspec bounds, CI matrix. |

### Conventions

| Skill | What it does |
|---|---|
| `code-review` | The review procedure `rails-review` uses: what to check and how to report it. |
| `review-architecture` | Fat models and controllers, service boundaries, misplaced responsibilities. |
| `refactor-code` | Changes structure without changing behavior, under existing tests. |
| `apply-code-conventions` | Day-to-day Rails conventions by file path. |
| `apply-stack-conventions` | Conventions for a PostgreSQL + Hotwire + Tailwind stack. |

## Repository layout

```text
skills/<name>/SKILL.md   one skill; optional EXAMPLES.md, references/ and assets/ next to it
directory.json           registry of every skill path (checked by the validator)
skills.sh.json           the groups shown above, used by installers
hooks/session-start      SessionStart hook that reminds the agent to use the active profile
personal-evals/          evaluation scenarios, not loaded at runtime
scripts/                 validators
docs/                    maintainer docs
```

## Contributing

Run the checks before opening a pull request:

```sh
./scripts/validate-skills.sh          # registry, frontmatter, description length, stale skill names
./scripts/validate-evals.sh           # eval scenario metadata
ruby spec/eval_context_builder_spec.rb
npx -y markdownlint-cli2@0.24.2 '**/*.md'
```

- Start a new skill from [docs/skill-template.md](docs/skill-template.md), register it in `directory.json`, and add it to a group in `skills.sh.json`.
- A skill's `description` says when to use it, not how. Keep it under 600 characters; the procedure goes in the body.
- Rails-specific rules belong here. Plain-Ruby patterns belong in ruby-core-skills.
- More in [docs/](docs/README.md): architecture, skill design principles and structure.

## Migration

Skill names from version 7 and earlier map to:

| Old persona | Use |
|---|---|
| `tdd`, `bug-fix` | `rails-feature` |
| `review` | `rails-review` |
| `quality`, `setup` | `rails-maintenance` |
| `background-job`, `graphql` | `implement-background-job`, `implement-graphql` |
| `migration` | `rails-feature` to implement; `review-migration` to review production risk |
| `engine` | `create-engine`, `review-engine` or `release-engine`, depending on the task |
| `rails-agent-skills` catalog | `work-router` |

## License

[MIT](LICENSE)
