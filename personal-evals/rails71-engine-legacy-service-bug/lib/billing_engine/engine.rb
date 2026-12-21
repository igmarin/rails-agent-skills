# frozen_string_literal: true

module BillingEngine
  class Engine < ::Rails::Engine
    isolate_namespace Billing
  end
end
