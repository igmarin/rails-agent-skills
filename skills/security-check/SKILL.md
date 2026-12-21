---
name: security-check
type: atomic
description: Use when a Rails diff or audit touches authentication, authorization, params, redirects, uploads, secrets, seeds or dynamic constants, to find exploitable XSS, CSRF, SQL injection, IDOR, mass assignment or leaked credentials.
---

# Security Check

Report exploitable issues, not style. Treat every request value, header, path segment, job argument and uploaded file as hostile.

## Secrets

- Never print a secret, token, API key, password or cookie value. Report the file:line and the credential type only, for example `config/initializers/foo.rb:12 — API key in plain text`.
- Never read a filled-in `.env`; read `.env.example` instead.
- No hardcoded credentials in code, seeds, factories or examples. Use `Rails.application.credentials` in production and `ENV.fetch('DEFAULT_SEED_PASSWORD', SecureRandom.hex(16))` for dev and test data.
- Never copy production data into seeds or fixtures.

## Scanners

Run `bin/brakeman` (or `bundle exec brakeman`) and `bundle exec bundler-audit check --update` when the app has them. Treat each result as a lead: confirm it in the code before reporting. Check gem versions against the live advisory database, not a version written in this card. If a tool is missing, say so.

## What to check

| Area | Rule |
|---|---|
| Authentication | Use `has_secure_password` or the Rails 8 authentication generator over hand-rolled auth; `rate_limit` on login, signup and password reset. |
| Authorization | Every action that reads or writes a record checks the current user's right to it; scope finds (`current_user.orders.find(id)`), never a bare `Order.find(params[:id])`. Load `implement-authorization` for policy work. |
| Params | `params.expect` (Rails 8) or `require`/`permit` with an explicit allowlist. Never `permit!`. Never permit `role`, `admin` or other privilege fields from user input. |
| SQL | Bind parameters or hash conditions. No string interpolation into `where`, `order`, `pluck` or raw SQL. |
| Dynamic constants | Never `constantize`, `safe_constantize`, `send` or `public_send` on request data. Map input to literal constants with a fixed hash (`{ 'v1' => V1::Serializer }.fetch(version)`) and reject unknown values before dispatch. |
| Redirects | Relative paths or an allowlist; never `redirect_to params[:return_to]`. |
| Output | No `html_safe` or `raw` on user content; sanitize rich text. |
| CSRF | `protect_from_forgery` active for session-authenticated controllers; API-only controllers use token auth instead. |
| Files | Validate content type, size and destination; never trust the client filename. Active Storage variants run uploads through libvips or ImageMagick: check `activestorage` against current advisories and restrict accepted types. |
| Outbound calls | URLs built from user input need an allowlist (SSRF). |
| Jobs | Job arguments are an entry point: validate them like controller params. |
| Logs | `filter_parameters` covers passwords, tokens and PII; no secrets in log lines. |

## Severity

Use the scale from `rails-baseline`.

- Critical: missing or bypassable authorization on sensitive data, any injection (SQL, shell, YAML, `constantize` on input), `permit!` or privilege fields in a permit list, `html_safe` on user content, a committed secret, an open redirect or SSRF.
- High: weak upload validation, PII or credentials in logs, CSRF disabled on a session controller, missing `rate_limit` on auth endpoints, hand-rolled auth where a framework primitive exists.
- Medium: defense-in-depth gaps with no direct exploit path.

Before reporting, confirm each finding has a concrete path: input, where it reaches, impact. Drop false positives such as `html_safe` on a developer-defined constant.

## Finding format

```text
Critical — app/controllers/documents_controller.rb:42
Path: params[:id] → Document.find → any user's document is returned (IDOR)
Fix: current_user.documents.find(params[:id])
```

Use placeholders such as `<TOKEN>` in any example payload; never the real value.

Common false beliefs: [PITFALLS.md](PITFALLS.md).
