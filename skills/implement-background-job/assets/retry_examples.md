# Retry and discard examples

1) Idempotent retry example

class FetchDataJob < ApplicationJob
  retry_on Net::ReadTimeout, attempts: 4, wait: :polynomially_longer
  discard_on ActiveRecord::RecordNotFound

  def perform(resource_id)
    resource = Resource.find(resource_id)
    ApiClient.fetch(resource.api_endpoint)
  end
end

2) Long-running breakdown pattern

Rails 8.1+: prefer `ActiveJob::Continuable` steps with a cursor so the job resumes after interruption. Otherwise, split large export into smaller jobs that write to a shared storage object and then enqueue a finalizer job.

3) Backoff strategy

Use Sidekiq's built-in exponential backoff for background workers; for ActiveJob, prefer `wait: :polynomially_longer` (`:exponentially_longer` was removed in Rails 7.2).
