# Glossary

## Baseline

`rails-baseline`: the one skill that loads with any Rails code change or review. It holds the house conventions, the service result contract, the RSpec style and the review severity scale.

## Card

An on-demand skill loaded only when the diff or task touches its area, for example `review-migration` for `db/migrate` changes. This pack has 7 cards, plus the baseline and `rails-engine` (see the groups in `skills.sh.json`).

## Workflow

`intake`, `heads-down` and `ship-gate` in agnostic-planning-skills. They own the loop (failing test, smallest change, commit, review, draft PR). This pack supplies the Rails rules they apply.

## HITL gate

The only points where the agent stops for the user: production data, secrets, deploy, gem push or release, force push, history rewrite, data-deleting migrations, anything irreversible.
