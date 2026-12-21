# Billing Engine Refund Bug

## User prompt

"Bug: Billing::Refund accepts refunds larger than the charged amount. Fix it."

## Repo context

This directory is the `billing_engine` gem, a Rails engine. `StripeClient` comes from the `stripe_client` gem, which exposes only class methods.
