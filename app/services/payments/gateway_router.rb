module Payments
  # Picks the adapter for a payment method. Real providers are used once their credentials are
  # configured (Rails credentials under payments.<provider>); otherwise the demo adapter simulates them.
  class GatewayRouter
    PROVIDERS = {
      "fina_pay" => "fina_pay", "mada" => "moyasar", "apple_pay" => "moyasar", "stc_pay" => "moyasar", "tabby" => "tabby"
    }.freeze
    ONLINE_METHODS = PROVIDERS.keys.freeze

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
