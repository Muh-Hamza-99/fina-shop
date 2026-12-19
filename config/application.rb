require_relative "boot"

require "rails/all"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module FinaShop
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 8.1

    # Please, add to the `ignore` list any other `lib` subdirectories that do
    # not contain `.rb` files, or that should not be reloaded or eager loaded.
    # Common ones are `templates`, `generators`, or `middleware`, for example.
    config.autoload_lib(ignore: %w[assets tasks])

    # Configuration for the application, engines, and railties goes here.
    #
    # These settings can be overridden in specific environments using the files
    # in config/environments, which are processed later.
    #
    config.time_zone = "Riyadh"
    # config.eager_load_paths << Rails.root.join("extras")

    # Arabic-first, bilingual storefront and admin.
    config.i18n.available_locales = %i[ar en]
    config.i18n.default_locale = :ar
    config.i18n.fallbacks = [ :en ]

    # Root domain for host routing (see Hosts): apex = marketing/signup,
    # app.<root> = merchant admin, <slug>.<root> = storefronts.
    # structure.sql keeps the row-level security policies (schema.rb can't express them).
    config.active_record.schema_format = :sql

    config.x.root_domain = ENV.fetch("ROOT_DOMAIN", "fina.shop")
    # Merchants point their own domain here with a CNAME (see Domains::DnsCheck).
    config.x.custom_domain_target = ENV.fetch("CUSTOM_DOMAIN_TARGET", "stores.fina.shop")

    # How buyer sign-in codes are sent (see app/services/otp.rb). Development also shows the code on screen.
    config.x.otp_deliverer = ENV["OTP_DELIVERY"] == "live" ? "Otp::LiveDeliverer" : "Otp::LogDeliverer"
    config.x.show_otp_codes = false

    # How WhatsApp messages are sent (see app/services/whatsapp.rb).
    config.x.whatsapp_channel = ENV["WHATSAPP_CHANNEL"] == "cloud" ? "Whatsapp::CloudApiClient" : "Whatsapp::DemoChannel"

    # Sender for all email (store emails show the store name and reply to the store).
    config.x.mail_from = ENV.fetch("MAIL_FROM", "no-reply@fina.shop")
    # Where database backups go (see app/services/backups.rb).
    config.x.backup_service = ENV.fetch("BACKUP_SERVICE", "backups_local").to_sym
    # Renders quote and invoice PDFs (see app/services/pdf.rb).
    config.x.pdf_renderer = "Pdf::ChromeRenderer"

    # AI catalog import and copy suggestions (see app/services/ai.rb).
    config.x.ai_client = "Ai::ClaudeClient"
    config.x.ai_model = ENV.fetch("AI_MODEL", "claude-opus-5-5")

    # Public demo store (see app/lib/demo.rb and db/seeds/demo.rb).
    config.x.demo_mode = ENV.fetch("DEMO_MODE", "true") != "false"
    config.x.demo_store_subdomain = ENV.fetch("DEMO_STORE", "elshohail")
  end
end
