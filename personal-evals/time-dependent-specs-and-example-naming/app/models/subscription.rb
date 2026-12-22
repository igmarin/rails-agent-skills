# frozen_string_literal: true

class Subscription < ApplicationRecord
  TRIAL_DAYS = 14

  belongs_to :user

  # Returns true if the subscription is still within the trial period
  def trial?
    created_at > TRIAL_DAYS.days.ago
  end

  # Returns true if the subscription's expiry date has passed
  def expired?
    expires_at < Time.current
  end

  # Returns the number of whole days remaining before expiry (negative if expired)
  def days_remaining
    ((expires_at - Time.current) / 1.day).ceil
  end

  # Returns true if the subscription is active: not expired and confirmed by billing
  def active?
    !expired? && confirmed?
  end
end
