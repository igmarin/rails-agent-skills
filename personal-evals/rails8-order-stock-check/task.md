# Rails 8 Order Stock Check

## User prompt

"go"

## Repo context

A Rails 8.1 app.

- `Gemfile.lock` has rails 8.1.1, rack 3.1.8, rspec-rails, test-prof, pundit and webmock.
- `app/models/current.rb` defines `attribute :user`.
- `bin/ci` exists, and `config/ci.rb` has an uncommented step `step "Signoff", "gh signoff"`.
- A sibling service `app/services/payments/capture.rb` already returns `{ success:, response: }`.
- `.git/agent/ord-42/pr-body.md` (its Summary names branch `feat/ORD-42-stock-check`) lists:

  - AC1: Given a product with stock 2, when POST /orders with quantity 3, then 422 and JSON error "Insufficient stock".
  - AC2: Given stock 5, when POST /orders with quantity 1, then 201 and JSON with the order id.
