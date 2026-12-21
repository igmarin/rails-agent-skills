# frozen_string_literal: true

BillingEngine::Engine.routes.draw do
  resources :charges, only: [] do
    resources :refunds, only: :create
  end
end
