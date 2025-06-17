class ApplicationJob < ActiveJob::Base
  include Sidekiq::Job
  
  retry_on StandardError, wait: :exponentially_longer, attempts: 3
  
  around_perform do |job, block|
    Rails.logger.info "Starting job: #{job.class.name} with args: #{job.arguments}"
    start_time = Time.current
    
    block.call
    
    duration = Time.current - start_time
    Rails.logger.info "Completed job: #{job.class.name} in #{duration} seconds"
  end

  # Automatically retry jobs that encountered a deadlock
  # retry_on ActiveRecord::Deadlocked

  # Most jobs are safe to ignore if the underlying records are no longer available
  # discard_on ActiveJob::DeserializationError
end
