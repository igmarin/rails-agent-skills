# Rails 7.1 Engine Legacy Service Bug

## User prompt

"Bug: Billing::Refund accepts refunds larger than the charged amount. Fix it."

## Repo context

The gem `billing_engine`, a Rails engine.

- No `Gemfile.lock` is committed.
- The gemspec has `add_dependency 'rails', '>= 7.1', '< 9'` and does not include test-prof.
- The existing `app/services/billing/refund.rb` returns `OpenStruct.new(ok?: true, value: refund)`.
- The existing `spec/services/billing/refund_spec.rb` stubs `allow(StripeClient).to receive(:create_refund)`. StripeClient is a third-party gem that only exposes class methods.
- A refunds controller uses `params.require(:refund).permit(:amount)`.
