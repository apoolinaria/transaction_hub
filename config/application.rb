require_relative "boot"

require "rails/all"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module TransactionHub
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 8.1
    # Using Good Job for background job processing because its used our postgres database for job storage
    # and doesn't require additional infrastructure like Redis but still gives us the ability to enqueue jobs and
    # track their progress with UI. 
    config.active_job.queue_adapter = :good_job
    config.good_job.cron = {
      sync_all_accounts: {
        cron:        "*/30 * * * *",
        class:       "SyncJob",
        description: "Sync all bank accounts and credit cards"
      }
    }

    # Please, add to the `ignore` list any other `lib` subdirectories that do
    # not contain `.rb` files, or that should not be reloaded or eager loaded.
    # Common ones are `templates`, `generators`, or `middleware`, for example.
    config.autoload_lib(ignore: %w[assets tasks])

    # Configuration for the application, engines, and railties goes here.
    #
    # These settings can be overridden in specific environments using the files
    # in config/environments, which are processed later.
    #
    # config.time_zone = "Central Time (US & Canada)"
    # config.eager_load_paths << Rails.root.join("extras")
  end
end
