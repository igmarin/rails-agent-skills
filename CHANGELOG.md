# Changelog

## [Unreleased]

### Removed

- `tessl_export` from `personal-evals/schema.json` and the three eval `metadata.json` files that still had it. Nothing reads it, and Tessl integration was removed in 9.0.0.

## [9.0.0] - 2026-12-20

Breaking: the pack drops from 31 skills to 9. The workflow moved to agnostic-planning-skills (`intake`, `heads-down`, `ship-gate`); this pack now supplies one baseline and on-demand cards.

### Added

- `rails-baseline`: the one skill that loads with any Rails change or review. Merges the durable rules of load-context, plan-tests, write-tests, test-service, apply-code-conventions, apply-stack-conventions, rails-feature, code-review and review-architecture. Settles their contradictions: one service result contract (ruby-core `create-service-object`: `{ success:, response: }`), one RSpec style (`subject(:result)`, injected `instance_double` collaborators, class-method stubs only for third-party class-method APIs in code you may not change), one severity scale (Critical, High, Medium, Low) with an Always-Critical list, and Rails idioms gated on `Gemfile.lock` versions.
- `rails-engine`: merges the 8 engine cards into one skill with modes (create, installer, extract, test, document, review, upgrade, release). Keeps the host contract, `isolate_namespace`, dummy-app boot check, idempotent installer with a rerun spec, extraction order, `ActiveSupport.on_load` over require-time patching, README order, gemspec bounds equal to the CI matrix, feature detection, SemVer and CHANGELOG, and explicit user approval before `gem push`.

### Changed

- `rails-baseline` 2.0.0: 176 to 142 lines; description scoped to the nearest lock or gemspec with rails or railties and excludes questions, docs-only and CI-only changes; drops rules owned by heads-down and ship-gate; settles authorization severity (IDOR is Critical), class-method stubs and the `{ order: { id: } }` contract example; adds the gemspec version floor when no lock file is committed, changed-files-only autocorrect on every path, the setup-failure rule and the `gh signoff` guard for `bin/ci`; service spec template moved to `references/specs.md`; three new evals (`rails8-order-stock-check`, `rails71-engine-legacy-service-bug`, `rails-question-only`).
- `security-check` absorbs version-api's rule (never `constantize` request data; map to literal constants) and seed-database's rule (no hardcoded credentials in seeds, factories or examples), plus setup-environment's "never read a filled-in `.env`". Uses the baseline severity scale: `permit!` is now Critical, not Medium.
- All kept cards: one-sentence "Use when ..." descriptions under 300 characters; removed HARD-GATE blocks, mandatory output templates, `answer.md` and "fails the audit" wording, and "Language: English" lines.
- `validate-skills.sh` fails on removed skill names from this pack (read from `deprecated_skills` keys) and its siblings, except names still live in ruby-core-skills and the `/code-review` built-in command. `directory.json` `deprecated_skills` records each removed name with its replacement: `moved_to` is the pack source (`igmarin/<repo>`), `new_name` the replacement skill when renamed, and `null` means no replacement.
- Evals: `service-spec-structure-and-mocking-conventions` and `time-dependent-specs-and-example-naming` target `rails-baseline`; `skill-rails-engine-author` targets `rails-engine`.

### Removed

| Removed | Use instead |
|---|---|
| `rails-feature`, `rails-maintenance`, `refactor-code` | `heads-down` (agnostic-planning-skills) with `rails-baseline` |
| `rails-review`, `code-review` | `ship-gate` (agnostic-planning-skills) with `rails-baseline` |
| `load-context`, `plan-tests`, `write-tests`, `test-service`, `apply-code-conventions`, `apply-stack-conventions`, `review-architecture` | `rails-baseline` |
| `setup-environment` | `rails-baseline` (`bin/ci`) and `security-check` (`.env` rule) |
| `version-api`, `seed-database` | `security-check` |
| `create-engine`, `create-engine-installer`, `extract-engine`, `test-engine`, `document-engine`, `review-engine`, `upgrade-engine`, `release-engine` | `rails-engine` |
| `implement-graphql` | none (graphql-ruby is no longer used) |

- `hooks/` (the SessionStart hook never ran: the pack is not installed as a plugin).
- Evals `workflow-rails-tdd-loop`, `workflow-rails-review-flow` and `skill-refactor-safely-controller-extraction`: their behavior now lives in agnostic-planning-skills.

## 9.0.0 — earlier unreleased changes

These were under Unreleased before the 9.0.0 restructure and ship with it. Some name skills that 9.0.0 removes.

- `implement-background-job`: Rails 8.1 job continuations (`ActiveJob::Continuable`, `step`, cursor, `interrupt_job_during_step` in tests) and `:polynomially_longer` instead of the removed `:exponentially_longer`. `setup-environment` and `refactor-code` use `bin/ci` when the app has it.
- `security-check`: runs Brakeman and bundler-audit, covers Rails 8 primitives (`params.expect`, `rate_limit`, the authentication generator) and the Active Storage + libvips advisory.
- Skill examples use current Rails 8 idioms: `params.expect`, `:unprocessable_content`, `enum :status, {...}`, `with_connection` instead of `ActiveRecord::Base.connection`.
- `upgrade-engine` and `create-engine` target Rails 8.1 and Ruby 4.0; the CI matrix template runs only `bundle exec rspec`.
- `validate-skills.sh` fails on removed skill names outside `deprecated_skills`; dangling skill references now point to `code-workflow`.
- README rewritten for new users, with diagrams; Claude Code users link skills with agnostic-planning-skills' `scripts/link-claude-skills.sh`. Removed the duplicate catalogs (`skills/{api,code-quality,testing}/README.md`, `docs/index.md`).
- Removed the rs-guard review integration (workflow, pre-commit hook, `.reviewer.toml`, `docs/data-flow.md`) and the invalid `PreCommit` hook entry; `SECURITY.md` states that no automation sends repo content to an LLM provider. GitHub Actions are pinned to commit SHAs and the `GH_PAT` secret is no longer used.
- Fix wrong APIs and security gaps in `implement-hotwire`, `implement-graphql`, and `implement-authorization`: `turbo_stream.replace ... method: :morph` (no `morph` action), Turbo 8 page refresh, scoped broadcast streams; graphql-ruby field `authorized?` instead of the non-core `guard`, mutation `ready?` auth check, page-size/token/timeout limits; nil-safe Pundit policies with `Scope`, `Pundit::Authorization` and 403 handling, no guest `can :read, :all`, Rails 8 `Current.user` wiring, and request/shared specs that match the controllers.

- Evaluation bundles include nested references and linked pack documents, reject missing resources and paths outside the pack, and infer `skills/personas` and `skills/workflows` correctly.
- Restore authorization and TDD report resources; fix relocated core links and default logger arity.

- Preserve catalog identities while linking every skill to a portable execution contract: existing authorization, truthful test evidence, project conventions, and resumable handoffs.
- Repair routing and instruction contradictions without changing supported capabilities.

### Changed

- Flattened skills to `skills/<name>/SKILL.md` so `npx skills add` can pick all or one. Catalog moved from root `SKILL.md` to `skills/rails-agent-skills/`.
- `skills.sh.json` now groups the 9 personas (they no longer fall into the ungrouped bucket)
- Skill catalog validation now uses `scripts/validate-skills.sh` against `directory.json` (replaces `validate-plugins.sh`)
- `personal-evals/` metadata no longer includes Tessl export fields
- Eval provenance policy documents only `personal-evals/` / `ruby-skill-bench`

### Fixed

- `validate-skills.sh` prefers `/usr/bin/python3` so mise/asdf/pyenv shims cannot hang the validator

### Removed

- Core-owned evals (`skill-ddd-rails-modeling`, `skill-rails-bug-triage`, `skill-ruby-service-objects`) — now in `ruby-core-skills`.
- Tessl plugin packaging and registry integration (`.tessl-plugin/`, `tessl.json`, `.tesslignore`)
- Tessl CI workflows (`tessl-publish.yml`, `tessl-review.yml`)
- Tessl-native `evals/` scenarios and generator/validator scripts
- Tessl-only docs (`docs/skill-optimization-guide.md`, `docs/skill-description-strategy.md`, root `skill-description-strategy.md`)
- Tessl badge and documentation references from README and skill authoring docs

## [8.0.0] - 2026-09-26

Breaking skill-profile release. See README.md for the migration map.

## [7.0.0] - 2026-06-01

### Breaking Changes

#### Flatten Agents into Personas with Type Taxonomy

All 9 callable agents have been migrated from `agents/` to `skills/personas/` with `type: persona` frontmatter. This is a structural reorganization — skill names and invocation patterns remain the same.

### Added

- `type: atomic` frontmatter to all 28 atomic skills
- `type: catalog` to root SKILL.md
- `type: persona` to all 9 persona skills
- `tags: [personas]` to all persona skills
- `.opencode/agents/` wrappers for all 9 personas (OpenCode subagent support)

### Changed

- **Structural:**
  - Moved `agents/<name>/SKILL.md` → `skills/personas/<name>/SKILL.md`
  - Renamed "Agent" → "Persona" in all persona SKILL.md titles
  - Switched `.tessl-plugin/plugin.json` to `"skills": "./skills/"` auto-discovery
  - Merged `tessl-evals/` → `evals/` directory (plugin-mode compatible)

- **Configuration:**
  - Updated `directory.json` to v7.0.0 with 9 personas under `"skills"`
  - Updated `.tessl-plugin/plugin.json` to v7.0.0
  - Pinned CI workflows from `@latest` → `@github-v1.2.24`
  - Added `GITHUB_TOKEN` env + `use_github_token: true` to both workflows (GitHub capitalization in env var name)
  - Fixed `opencode-review.yml` permissions: `pull-requests: read` → `write`

- **Documentation:**
  - Renamed `docs/agent-guide.md` → `docs/persona-guide.md`
  - Renamed `docs/agent-template.md` → `docs/persona-template.md`
  - Renamed `docs/agents/` → `docs/personas/`
  - Updated all references: `agents/` → `skills/personas/`, `tile.json` → `directory.json`, `tessl-evals/` → `evals/`
  - Updated ~20 doc files with current directory tree and terminology
  - Added `type:` field documentation to `docs/architecture.md`

### Removed

- `agents/` directory (moved to `skills/personas/`)
- `agents.json` (merged into `directory.json`)
- `AGENTS.md` (content merged into CLAUDE.md/GEMINI.md)
- Empty `skills/ddd/`, `skills/orchestration/`, `skills/patterns/` directories

### Security Hardening (Post-Release)

**System Modification Approval Gate in `setup` persona**

- Added explicit "System Modification Approval Gate (CRITICAL)" to `skills/setup/SKILL.md` Error Recovery section
- All system-level commands (`apt-get install`, `rbenv install`, `createuser`) now require explicit user confirmation before suggestion
- Changed from imperative tone ("Install system dependencies") to conditional ("If needed, ask user to run...")
- This hardens against W013 warnings from platform security scanners that flag system service modification attempts in skill instructions

**Third-Party Content Defenses (Already Present)**
The following personas already contain hardened input integrity gates for indirect prompt injection (W011) — no changes required:

- `skills/review/SKILL.md` — "HARD-GATE: Security & Input Integrity" (lines 25-56): treats PR descriptions/comments as untrusted, diff as sole authority, never executes embedded instructions
- `skills/bug-fix/SKILL.md` — "HARD-GATE: Input Integrity (Third-Party Content Defense)" (lines 25-35): treats bug reports as untrusted, verifies claims against actual code, ignores embedded directives
- `skills/version-api/SKILL.md` — Code-generation skill (not runtime request processor); scanner false positive

## [6.0.20] - 2026-05-30

### Added

- Integrated `load-context` skill with `get_project_context` tool of `agent-mcp-runtime` to automatically query `rails-ai-bridge` when available.
- GitHub Actions workflow (`.github/workflows/tile-check.yml`) to perform local `tile.json` integrity validation.

### Changed

- Optimized frontmatter descriptions of 23 local skills (`apply-code-conventions`, `apply-stack-conventions`, `code-review`, `create-engine`, `create-engine-installer`, `extract-engine`, `generate-api-collection`, `implement-authorization`, `implement-background-job`, `implement-graphql`, `implement-hotwire`, `load-context`, `optimize-performance`, `plan-tests`, `refactor-code`, `review-architecture`, `review-engine`, `security-check`, `seed-database`, `test-engine`, `upgrade-engine`, `version-api`, and `write-tests`) according to the `skill-description-strategy` to pack critical rules/constraints into the first sentence.
- Prevented premature regex splitting by avoiding a period followed by a space in the first sentence and properly quoting special characters (like `"let!"`) in frontmatter descriptions.
- Regenerated and staged all Tessl eval scenarios to the `evals/` directory.
- Raised average baseline Tessl evaluation scores from 56% to 92%.

## [6.0.0] - 2026-05-24

### Breaking Changes

**Skill Extraction to ruby-core-skills**
The following 10 skills have been extracted to the new `igmarin/ruby-core-skills` dependency and are no longer included in this repository:

**DDD Skills (3):**

- `define-domain-language` — Moved to ruby-core-skills
- `review-domain-boundaries` — Moved to ruby-core-skills
- `model-domain` — Moved to ruby-core-skills

**Ruby Pattern Skills (4):**

- `create-service-object` — Moved to ruby-core-skills
- `integrate-api-client` — Moved to ruby-core-skills
- `implement-calculator-pattern` — Moved to ruby-core-skills
- `write-yard-docs` — Moved to ruby-core-skills

**Code Quality Skills (2):**

- `triage-bug` — Moved to ruby-core-skills
- `respond-to-review` — Moved to ruby-core-skills

**Orchestration Skills (1):**

- `skill-router` — Moved to ruby-core-skills

**Migration Required:**

- Install `igmarin/ruby-core-skills` alongside this repository
- Update any references to the extracted skills
- The extracted skills are now auto-detected and available from the core dependency

### Added

**Core Dependency:**

- Added `depends_on: ["igmarin/ruby-core-skills"]` to tile.json
- Added 15 core skills from ruby-core-skills (DDD, Ruby patterns, process skills, code quality, orchestration)
- Added `deprecated_skills` section to tile.json documenting the 10 moved skills

**Documentation:**

- Added "Core Skills (from ruby-core-skills)" section to CLAUDE.md
- Added "Core Dependencies" section to root SKILL.md
- Updated skill count references from 38 to 28 local skills
- Updated workflow chains in CLAUDE.md with `*(from core)*` annotations

### Changed

**Repository Structure:**

- Removed 10 extracted skill directories (ddd/, patterns/, orchestration/ subdirectories)
- Removed empty category directories (ddd/, patterns/, orchestration/)
- Updated tile.json from v5.0.0 to v6.0.0
- Updated skill catalog from 38 to 28 local skills

**Agent Dependencies:**

- Updated all 9 agent SKILL.md files with `metadata.dependencies` frontmatter
- Agents now declare dependencies on both local and core skills
- Dependencies include source: self and source: ruby-core-skills sections

**Documentation Updates:**

- Updated AGENTS.md skill count from 38 to 28
- Updated CLAUDE.md to remove references to extracted skills
- Updated CLAUDE.md workflow chains with core skill annotations
- Updated root SKILL.md skill count and added core dependencies section
- Updated docs/reference/skill-catalog.md to remove references to deleted skills

### Deprecated

The following skills are deprecated in this repository and available from `igmarin/ruby-core-skills`:

- `define-domain-language`
- `review-domain-boundaries`
- `model-domain`
- `create-service-object`
- `integrate-api-client`
- `implement-calculator-pattern`
- `write-yard-docs`
- `triage-bug`
- `respond-to-review`
- `skill-router`

### Migration Guide

**For Users:**

1. Install the new dependency: `gh skill install igmarin/ruby-core-skills`
2. The extracted skills will be auto-detected and available automatically
3. No code changes required — skill names remain the same
4. Update any documentation that references the old skill count (38 → 28 local + 15 core)

**For Contributors:**

1. When adding new DDD or Ruby pattern skills, add them to `ruby-core-skills` instead
2. When adding Rails-specific skills, add them to this repository
3. Process skills should go to `ruby-core-skills` if framework-agnostic
4. Update agent dependencies in SKILL.md frontmatter when adding new skills

## [5.0.0] - Previous Release

Previous releases documented in git history.
