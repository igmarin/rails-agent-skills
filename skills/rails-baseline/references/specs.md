# Spec templates

Load when you need a starting shape the repo's neighbors do not give you. The rules live in `SKILL.md`; these only show them applied.

## Service spec

```ruby
# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Plans::Change do
  describe '.call' do
    subject(:result) { described_class.call(account: account, plan: plan, notifier: notifier) }

    let(:account) { create(:account) }
    let(:plan) { 'team' }
    let(:notifier) { instance_double(Plans::Notifier, deliver: true) }

    context 'when the plan exists' do
      it 'returns success' do
        expect(result[:success]).to be(true)
      end

      it 'sends the notice' do
        result
        expect(notifier).to have_received(:deliver).with(account_id: account.id, plan: 'team')
      end
    end

    context 'when the plan is unknown' do
      let(:plan) { 'legacy' }

      it 'returns the error message' do
        expect(result[:response][:error][:message]).to eq(described_class::UNKNOWN_PLAN)
      end
    end
  end
end
```

## Request spec

```ruby
# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'POST /orders', type: :request do
  let(:user) { create(:user) }
  let(:product) { create(:product, stock: 5) }
  let(:params) { { order: { product_id: product.id, quantity: 1 } } }

  before { sign_in user }

  context 'when the product is in stock' do
    it 'returns 201' do
      post orders_path, params: params, as: :json
      expect(response).to have_http_status(:created)
    end

    it 'creates the order' do
      expect { post orders_path, params: params, as: :json }.to change(Order, :count).by(1)
    end
  end

  context 'when the product is out of stock' do
    let(:product) { create(:product, stock: 0) }

    it 'returns the error message' do
      post orders_path, params: params, as: :json
      expect(response.parsed_body['error']).to eq('Out of stock')
    end
  end
end
```

## Model spec with time

```ruby
# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Subscription, type: :model do
  describe '#trial?' do
    subject(:subscription) { build_stubbed(:subscription, created_at: created_at) }

    before { freeze_time }

    context 'when created 13 days ago' do
      let(:created_at) { 13.days.ago }

      it { is_expected.to be_trial }
    end

    context 'when created 15 days ago' do
      let(:created_at) { 15.days.ago }

      it { is_expected.not_to be_trial }
    end
  end
end
```

## Job spec

```ruby
# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Invoices::SendReminderJob, type: :job do
  let(:invoice) { create(:invoice, :overdue) }

  it 'enqueues on the default queue' do
    expect { described_class.perform_later(invoice.id) }.to have_enqueued_job.on_queue('default')
  end

  it 'does nothing on a second run' do
    described_class.perform_now(invoice.id)
    expect { described_class.perform_now(invoice.id) }.not_to change { ActionMailer::Base.deliveries.count }
  end
end
```

When a caller's spec needs the job's effect, not just the enqueue, wrap the call in `perform_enqueued_jobs { ... }`.

## Collaborator built inside the class

Prefer injecting the collaborator. When the class builds it and you may not change the class:

```ruby
let(:client) { instance_double(CarrierApi::Client) }

before do
  allow(CarrierApi::Client).to receive(:new).and_return(client)
  allow(client).to receive(:track).and_return(tracking_response)
end
```

## Hash factory for API responses

```ruby
# spec/factories/carrier_api/tracking_response_factory.rb
FactoryBot.define do
  factory :tracking_response, class: Hash do
    status { 'in_transit' }
    tracking_number { 'TRK001' }

    initialize_with { attributes.stringify_keys }
  end
end

# in the spec
let(:tracking_response) { build(:tracking_response, status: 'delivered') }
```

## Shared examples

Use them only when every including context needs the same setup. If each context needs different setup, write the examples out.
