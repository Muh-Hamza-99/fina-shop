module Payments
  # Picks the adapter for a payment method. Real providers are used once their credentials are
  # configured (Rails credentials under payments.<provider>); otherwise the demo adapter simulates them.
  class GatewayRouter
    PROVIDERS = {
      "fina_pay" => "fina_pay", "mada" => "moyasar", "apple_pay" => "moyasar", "stc_pay" => "moyasar", "tabby" => "tabby"
    }.freeze
    ONLINE_METHODS = PROVIDERS.keys.freeze
    # Provider checkout pages we may send buyers to (plus our own relative paths).
    CHECKOUT_HOSTS = %w[checkout.moyasar.com api.moyasar.com checkout.tabby.ai checkout.tabby.sa].freeze

    def self.safe_checkout_url?(url)
      uri = URI.parse(url.to_s)
      (uri.host.nil? && uri.path.start_with?("/") && !url.start_with?("//")) || (uri.scheme == "https" && CHECKOUT_HOSTS.include?(uri.host))
    rescue URI::InvalidURIError
      false
    end

    def self.adapter_for(method_type)
      provider = PROVIDERS.fetch(method_type) { raise ArgumentError, "unknown online payment method #{method_type}" }
      adapter = "Payments::#{provider.camelize}Adapter".safe_constantize
      configured?(provider) && adapter ? adapter.new : DemoAdapter.new
    end

    def self.configured?(provider)
      Rails.application.credentials.dig(:payments, provider.to_sym).present?
    end
  end
end
