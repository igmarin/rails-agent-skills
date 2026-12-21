# Review checklist by area

Load when reviewing a large diff and you want a per-area prompt. Report only what the diff shows, with file:line and the severity scale from `SKILL.md`.

| Area | Look for |
|---|---|
| Config | Secrets in plain files instead of encrypted credentials; Zeitwerk-incompatible file names; sensitive params missing from `filter_parameters`. |
| Routes | Non-RESTful routes where `resources` fits; nesting deeper than one level; missing constraints on user input. |
| Controllers | Business logic inline; `permit!`; unscoped `before_action`; records loaded without authorization or scoping to the current user. |
| Views | Logic that belongs in a helper or presenter; `raw` or `html_safe` on user content; hardcoded strings when the app uses I18n. |
| Models | Callbacks that call external services or other aggregates; enums without explicit values; missing `dependent:` on `has_many`; validations the database does not back. |
| Queries | Associations used in loops without `includes`; `present?` where `exists?` fits; `each` over large sets instead of `find_each`; interpolated SQL. |
| Migrations | Schema change and backfill in one migration; index on a large table without `algorithm: :concurrently` (Postgres); `NOT NULL` before backfill. Load `review-migration`. |
| Sessions | Complex objects in the session; sensitive values in unsigned cookies. |
| Caching | Cache keys that miss a dependency; caching per-user content in a shared key. |
| Jobs | Objects passed instead of ids; no idempotency guard before a side effect; no `retry_on` or `discard_on`. Load `implement-background-job`. |
| Tests | New behavior without a spec; specs that assert internals and break on refactor; class-method stubs on collaborators that could be injected; real network calls. |

Anti-patterns worth a finding:

- Thin controller, fat model: orchestration moved into a giant model method. It belongs in a service.
- N+1 hidden by small dev data: count queries in a request spec instead of trusting local speed.
- Hot-table migration mixed with a reversible schema change: split into separate deploys.
- Callbacks doing I/O: keep callbacks to persistence concerns; move I/O to a service or job.

After a Critical fix, or a fix touching queries, auth or migrations, rerun ship-gate's local review; it counts toward ship-gate's 2-round cap.
