# frozen_string_literal: true

FactoryBot.define do
  factory :subscription do
    user
    expires_at { 30.days.from_now }

    trait :confirmed do
      confirmed { true }
    end
  end
end
