GoodJob.configure do |config|
  config.cron = Rails.application.config_for(:recurring)
end
