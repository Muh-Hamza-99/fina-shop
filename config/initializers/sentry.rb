# Error tracking: reports unhandled exceptions (web and jobs) to Sentry when SENTRY_DSN is set.
if ENV["SENTRY_DSN"].present?
  Sentry.init do |config|
    config.dsn = ENV["SENTRY_DSN"]
    config.environment = Rails.env
    config.release = ENV["KAMAL_VERSION"]
    config.breadcrumbs_logger = %i[active_support_logger http_logger]
    config.send_default_pii = false # buyers' phone numbers and emails stay out of error reports
    config.traces_sample_rate = ENV.fetch("SENTRY_TRACES_SAMPLE_RATE", "0").to_f
  end
end
