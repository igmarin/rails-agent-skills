---
name: implement-background-job
type: atomic
license: MIT
description: Use when a diff adds or changes an Active Job, Sidekiq or Solid Queue job, a perform_later call, a recurring job, or retry, discard and idempotency behavior.
metadata:
  version: 1.1.0
  user-invocable: "true"
---

# Implement Background Job

## Perform contract

`perform` does three things:

1. Load the record from the id it receives.
2. Return early when the work is already done or can never succeed (idempotency guard).
3. Delegate the side effect or orchestration to a service object.

If `perform` needs more, extract a service. A job with a side effect (charge, email, API call) checks idempotency before the side effect.

## Core Rules

| Aspect | Rule |
|--------|------|
| Arguments | Pass IDs, not objects |
| Retries | `retry_on` (explicit `attempts:`) for transient; `discard_on` for permanent errors |
| Backend (Rails 8) | Solid Queue (database-backed, no Redis) |
| Backend (Rails 7) | Sidekiq + Redis for high throughput |
| Recurring | `config/recurring.yml` (Solid Queue) or cron/sidekiq-cron |
| Long/batch work (Rails 8.1) | `include ActiveJob::Continuable` with `step` + cursor so a deploy or restart resumes instead of starting over; each step must still be idempotent |
| Anti-patterns | No ActiveRecord objects as args; no `:inline`/`:async` in production; no business logic in `perform` |

## Core Process

1. Write the job spec first (idempotency, retry, error handling) and run it red.
2. Write the job class following the perform contract above.
3. Add `retry_on` with explicit `attempts:` limit and `discard_on` for at least one permanent error.
4. Run the full test suite.
5. Enqueue or perform the job twice — confirm the second run is a no-op.
6. For recurring jobs, define them in `config/recurring.yml` (Rails 8) or the chosen scheduler config.

## Extended Resources

### Rails 8 vs Rails 7

| Aspect | Rails 7 and earlier | Rails 8 |
|--------|---------------------|---------|
| Default | No default; set `queue_adapter` (often Sidekiq) | **Solid Queue** (database-backed) |
| Dev/test | `:async` or `:inline` | Same |
| Recurring | External (cron, sidekiq-cron) | `config/recurring.yml` |
| Dashboard | Third-party (Sidekiq Web) | **Mission Control Jobs** |

### Examples

**Thin job with idempotency and retry:**

```ruby
class SendInvoiceReminderJob < ApplicationJob
  queue_as :default
  retry_on Net::OpenTimeout, wait: :polynomially_longer, attempts: 5
  discard_on ActiveRecord::RecordNotFound

  def perform(invoice_id)
    invoice = Invoice.find(invoice_id)
    return if invoice.reminder_sent_at?

    InvoiceReminders::Send.call(invoice:)
  end
end
```

**Resumable batch job (Rails 8.1, `ActiveJob::Continuable`):**

```ruby
class BackfillInvoiceTotalsJob < ApplicationJob
  include ActiveJob::Continuable

  def perform(account_id)
    @account = Account.find(account_id)

    step :recalculate do |step|
      @account.invoices.find_each(start: step.cursor) do |invoice|
        Invoices::RecalculateTotal.call(invoice:)
        step.advance! from: invoice.id # checkpoint: an interrupted job resumes after this record
      end
    end

    step :notify # runs the private #notify method once :recalculate completes
  end

  private

  def notify = AccountMailer.backfill_done(@account).deliver_later
end
```

Interruption is only checked at `advance!`, `set!`, `checkpoint!` and between steps, so call one inside long loops. Test resumption with `interrupt_job_during_step` from `ActiveJob::Continuation::TestHelper`.

**Service owns the side effect and state update:**

```ruby
module InvoiceReminders
  class Send
    def self.call(invoice:)
      InvoiceMailer.overdue(invoice).deliver_now
      invoice.update!(reminder_sent_at: Time.current)
    end
  end
end
```

- [BACKENDS.md](./BACKENDS.md) — Solid Queue vs Sidekiq setup, configuration details, and Redis requirements.
Load these files only when their specific content is needed:

- **[assets/job_patterns.md](assets/job_patterns.md)** — Use when implementing multi-step orchestration or batch job patterns
- **[assets/retry_examples.md](assets/retry_examples.md)** — Use when configuring `retry_on`/`discard_on` for specific error classes beyond the basic patterns above

## Related

- Solid Queue tables are migrations: `review-migration`.
- Job arguments are an entry point: validate them as `security-check` describes.
- Job spec shape: `rails-baseline` references/specs.md. Service called from `perform`: ruby-core `create-service-object`.
