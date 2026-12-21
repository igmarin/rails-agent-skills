---
name: review-migration
type: atomic
license: MIT
description: Use when a diff adds or changes a file in db/migrate, or when planning a schema change, column rename, index, backfill or NOT NULL constraint on a production Rails table.
metadata:
  version: 1.1.0
  user-invocable: "true"
---

# Review Migration

## Rules

- Never combine a schema change and a data backfill in one migration.
- Never add `NOT NULL` to a column that is not fully backfilled.
- Never drop a column before every code reference is removed and deployed.
- A migration that deletes data is a HITL gate: stop and get explicit user approval first.

## Core Process

1. Identify the database and table-size risk.
2. Separate schema changes from data backfills.
3. Check lock behavior for indexes, constraints, defaults, and rewrites.
4. Plan deployment order between app code and migration code.
5. Plan rollback or forward-fix strategy.

If the project uses `strong_migrations`, follow it. If it does not, apply the same safety rules manually.

## Safe Patterns and Common Mistakes

| Operation | Safe Pattern | Common Mistake | Why It Fails |
|-----------|-------------|----------------|------|
| Add column | Nullable first, backfill later, enforce NOT NULL last | `add_column :t, :col, :string, null: false, default: "x"` on large table | Table rewrite + lock (PG < 11) |
| Add index (large table) | `algorithm: :concurrently` (PG) / `:inplace` (MySQL) + `disable_ddl_transaction!` | `add_index :users, :email` without `algorithm: :concurrently` | Share lock blocks writes |
| Backfill data | Batch job outside migration transaction, throttle to reduce replication lag | `User.update_all(...)` inside migration | Transaction lock held for full duration |
| Rename column | Add new, copy data, migrate callers, drop old | Rename column directly | Breaks running app during deploy |
| Add NOT NULL | After backfill confirms all rows have values | Enforce NOT NULL before backfill completes | Fails or locks on rows missing values |
| Add foreign key | After cleaning orphaned records | Add FK without cleaning orphans | Constraint violation at migration time |
| Remove column | Remove code references first, deploy, then drop column | Drop column while code still reads it | `unknown attribute` errors at runtime |

For every step, state the expected lock or table-rewrite risk explicitly; if negligible, say why.

Deploy code that tolerates both old and new schemas during transitions.

## Code Examples

**Concurrent index (Rails / PostgreSQL):**

```ruby
class AddIndexOnUsersEmail < ActiveRecord::Migration[7.1]
  disable_ddl_transaction!

  def change
    add_index :users, :email, algorithm: :concurrently
  end
end
```

> `disable_ddl_transaction!` is required — concurrent index creation cannot run inside a transaction.

**Nullable-first column with deferred NOT NULL (Rails):**

```ruby
# Step 1 — Deploy: add nullable column
class AddConfirmedAtToUsers < ActiveRecord::Migration[7.1]
  def change
    add_column :users, :confirmed_at, :datetime
  end
end

# Step 2 — Backfill outside migration (background job or script)
User.in_batches(of: 1_000) do |batch|
  batch.update_all(confirmed_at: Time.current)
  sleep(0.05) # throttle to reduce replication lag
end

# Step 3 — Deploy: enforce NOT NULL only after all rows are filled
class ChangeConfirmedAtNotNull < ActiveRecord::Migration[7.1]
  def change
    change_column_null :users, :confirmed_at, false
  end
end
```

**Type change rollout (5-step):**

1. Add new typed column as nullable.
2. Dual-write old and new columns from application code.
3. Backfill in batches outside the migration transaction.
4. Read from new column after parity checks pass.
5. Stop writing old column, then drop it in a later deploy.

## Reporting

List risks first. For each: the migration step, the likely failure, the lock or rewrite risk, the safer rollout, and the rollback or forward fix. Use the severity scale from `rails-baseline`.

More lock and rewrite patterns: [PATTERNS.md](PATTERNS.md). Backfill jobs: `implement-background-job`. Migrations that move sensitive data: `security-check`.
