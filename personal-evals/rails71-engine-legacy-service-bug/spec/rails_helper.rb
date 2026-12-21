# frozen_string_literal: true

ENV['RAILS_ENV'] ||= 'test'
require_relative 'dummy/config/environment'
require 'rspec/rails'

ActiveRecord::Migrator.migrations_paths = [File.expand_path('../db/migrate', __dir__)]
ActiveRecord::Migration.maintain_test_schema!

RSpec.configure do |config|
  config.use_transactional_fixtures = true
  config.infer_spec_type_from_file_location!
end
