# frozen_string_literal: true

module Billing
  class RefundsController < ApplicationController
    def create
      charge = Charge.find(params[:charge_id])
      result = Refund.call(charge: charge, amount_cents: refund_params[:amount].to_i)

      if result.ok?
        render json: { refund_id: result.value[:id] }, status: :created
      else
        render json: { error: result.value }, status: :unprocessable_entity
      end
    end

    private

    def refund_params
      params.require(:refund).permit(:amount)
    end
  end
end
