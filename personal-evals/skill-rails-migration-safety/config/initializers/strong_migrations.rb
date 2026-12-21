# frozen_string_literal: true

# Mark existing migrations as safe
StrongMigrations.start_after = 20260915000000

# Set timeouts for migrations
StrongMigrations.lock_timeout = 10.seconds
StrongMigrations.statement_timeout = 1.hour

# Production runs PostgreSQL 15
StrongMigrations.target_version = 15
