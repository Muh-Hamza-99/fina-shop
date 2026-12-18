# Online payments. Providers are picked by Payments::GatewayRouter; each adapter implements
# create_checkout(transaction, return_url:) and verify(transaction, ...) -> { status:, amount_halalas:, currency:, raw: }.
module Payments
  # Provider settings: credentials payments.<provider>.<key>, or <PROVIDER>_<KEY> env vars.
  def self.setting(provider, key)
    Rails.application.credentials.dig(:payments, provider.to_sym, key.to_sym) || ENV["#{provider.upcase}_#{key.upcase}"]
  end
end
