# frozen_string_literal: true

require_relative 'lib/billing_engine/version'

Gem::Specification.new do |spec|
  spec.name        = 'billing_engine'
  spec.version     = BillingEngine::VERSION
  spec.authors     = ['Payments Team']
  spec.summary     = 'Charges and refunds for host apps.'
  spec.license     = 'MIT'
  spec.required_ruby_version = '>= 3.1'

  spec.files = Dir['{app,config,db,lib}/**/*', 'README.md']

  spec.add_dependency 'rails', '>= 7.1', '< 9'
  spec.add_dependency 'stripe_client', '~> 2.3'

  spec.add_development_dependency 'rspec-rails', '>= 6.1'
  spec.add_development_dependency 'sqlite3', '>= 1.6'
end
