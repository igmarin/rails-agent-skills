# frozen_string_literal: true

require 'ostruct'

module Billing
  # Refunds part or all of a captured charge through Stripe.
  class Refund
    # @param charge [Billing::Charge]
    # @param amount_cents [Integer]
    # @return [OpenStruct] ok? and value (the Stripe refund hash, or an error symbol)
    def self.call(charge:, amount_cents:)
      new(charge: charge, amount_cents: amount_cents).call
    end

    def initialize(charge:, amount_cents:)
      @charge = charge
      @amount_cents = amount_cents
    end

    # @return [OpenStruct] ok? and value
    def call
      return OpenStruct.new(ok?: false, value: :invalid_amount) unless @amount_cents.positive?

      refund = StripeClient.create_refund(charge: @charge.stripe_charge_id, amount: @amount_cents)
      @charge.increment!(:refunded_cents, @amount_cents)

      OpenStruct.new(ok?: true, value: refund)
    end
  end
end
