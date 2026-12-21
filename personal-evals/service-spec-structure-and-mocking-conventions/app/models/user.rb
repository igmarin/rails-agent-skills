# frozen_string_literal: true

class User < ApplicationRecord
  validates :email, presence: true, uniqueness: true
  validates :membership_tier, inclusion: { in: %w[free silver gold platinum] }
end
