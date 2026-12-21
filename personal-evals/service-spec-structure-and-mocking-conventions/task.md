# Membership Upgrade Notification Specs

## Problem/Feature Description

The engineering team at a SaaS platform has implemented a membership upgrade service that handles premium tier transitions. When a user upgrades their account, the service validates the request, charges the payment gateway, and sends a confirmation email via `MailgunClient`. The team lead has asked you to write a complete RSpec test suite for the service before any further development proceeds.

The service lives at `app/services/memberships/upgrade_service.rb`. Your job is to write the spec file covering the primary `.call` interface, including the success case, validation failure, and payment gateway failure scenarios.

## Output Specification

Produce the following file:

- `spec/services/memberships/upgrade_service_spec.rb` — complete RSpec spec for the service

Do not modify or add any other files.
