# Merchant subscriptions. Stripe Billing when a secret key is configured (credentials
# stripe.secret_key or STRIPE_SECRET_KEY); otherwise the demo adapter activates plans instantly.
module Billing
  def self.adapter = stripe_key.present? ? StripeAdapter.new : DemoAdapter.new

  def self.stripe_key = Rails.application.credentials.dig(:stripe, :secret_key) || ENV["STRIPE_SECRET_KEY"]
  def self.stripe_webhook_secret = Rails.application.credentials.dig(:stripe, :webhook_secret) || ENV["STRIPE_WEBHOOK_SECRET"]
end
