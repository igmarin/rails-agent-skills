# frozen_string_literal: true

class ApplicationController < ActionController::API
  include Pundit::Authorization

  before_action :set_current_user

  private

  def set_current_user
    Current.user = User.find_by(id: request.headers['X-User-Id'])
    head :unauthorized unless Current.user
  end
end
