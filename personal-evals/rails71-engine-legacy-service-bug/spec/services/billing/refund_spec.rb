# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Billing::Refund do
  describe '.call' do
    subject(:result) { described_class.call(charge: charge, amount_cents: amount_cents) }

    let(:charge) { Billing::Charge.create!(stripe_charge_id: 'ch_123', amount_cents: 5_000, refunded_cents: 0) }

    before do
      allow(StripeClient).to receive(:create_refund).and_return({ id: 're_123' })
    end

    context 'with a partial amount' do
      let(:amount_cents) { 2_000 }

      it 'returns the Stripe refund' do
        expect(result).to have_attributes(ok?: true, value: { id: 're_123' })
      end

      it 'records the refunded amount' do
        expect { result }.to change { charge.reload.refunded_cents }.from(0).to(2_000)
      end
    end

    context 'with a zero amount' do
      let(:amount_cents) { 0 }

      it 'returns invalid_amount' do
        expect(result).to have_attributes(ok?: false, value: :invalid_amount)
      end

      it 'does not call Stripe' do
        result
        expect(StripeClient).not_to have_received(:create_refund)
      end
    end
  end
end
