# frozen_string_literal: true

module Payments
  # Captures an authorized payment for an order.
  class Capture
    ALREADY_CAPTURED = 'ALREADY_CAPTURED'

    # @param order [Order]
    # @return [Hash] { success:, response: }
    def self.call(order:)
      new(order: order).call
    end

    # @param order [Order]
    def initialize(order:)
      @order = order
    end

    # @return [Hash] { success: true, response: { order: { id: } } } or { success: false, response: { error: { message: } } }
    def call
      return { success: false, response: { error: { message: ALREADY_CAPTURED } } } if @order.captured_at?

      @order.update!(captured_at: Time.current)
      { success: true, response: { order: { id: @order.id } } }
    end
  end
end
