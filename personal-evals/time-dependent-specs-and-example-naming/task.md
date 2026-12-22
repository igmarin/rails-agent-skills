# Trial Subscription Spec Coverage

## Problem/Feature Description

A B2B SaaS product has a `Subscription` model (`app/models/subscription.rb`) that tracks trial periods, expiration, and billing cycle boundaries. The model was written by a contractor and has minimal test coverage. The product team needs confidence in this logic before the billing migration goes out next sprint.

Your task is to write a thorough RSpec spec file for the `Subscription` model, covering all of its public methods.

## Output Specification

Produce the following file:

- `spec/models/subscription_spec.rb` — complete RSpec spec covering all public methods on the model

Do not modify or add any other files.
