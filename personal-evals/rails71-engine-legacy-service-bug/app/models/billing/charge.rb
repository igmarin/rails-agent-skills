# frozen_string_literal: true

module Billing
  class Charge < ApplicationRecord
    validates :stripe_charge_id, presence: true
    validates :amount_cents, numericality: { only_integer: true, greater_than: 0 }
    validates :refunded_cents, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  end
end
