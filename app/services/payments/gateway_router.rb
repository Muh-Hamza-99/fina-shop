module Payments
  # Picks the adapter for a payment method. Real providers are used once their secret key is
  # configured (see Payments.setting); otherwise the demo adapter simulates them.
  class GatewayRouter
    PROVIDERS = {
      "fina_pay" => "fina_pay", "mada" => "moyasar", "apple_pay" => "moyasar", "stc_pay" => "moyasar", "tabby" => "tabby"
    }.freeze
    ONLINE_METHODS = PROVIDERS.keys.freeze
    # Provider checkout pages we may send buyers to (plus our own relative paths).
    CHECKOUT_HOSTS = %w[checkout.moyasar.com api.moyasar.com moyasar.com checkout.tabby.ai checkout.tabby.sa pay.fina.sa].freeze

    def self.safe_checkout_url?(url)
      uri = URI.parse(url.to_s)
      (uri.host.nil? && uri.path.start_with?("/") && !url.start_with?("//")) || (uri.scheme == "https" && checkout_hosts.include?(uri.host))
    rescue URI::InvalidURIError
      false
    end

    # Fina Pay's checkout lives on its API's domain, which is configurable until the spec is final.
    def self.checkout_hosts
      fina_pay = URI(FinaPayAdapter.base_url).host.to_s.sub(/\Aapi\./, "")
      CHECKOUT_HOSTS + [ fina_pay, "checkout.#{fina_pay}" ]
    end

    def self.adapter_for(method_type)
      provider = PROVIDERS.fetch(method_type) { raise ArgumentError, "unknown online payment method #{method_type}" }
      adapter = "Payments::#{provider.camelize}Adapter".safe_constantize
      configured?(provider) && adapter ? adapter.new : DemoAdapter.new
    end

    # The adapter that created a transaction (for returns and webhooks).
    def self.adapter_named(provider)
      provider == "demo" ? DemoAdapter.new : "Payments::#{provider.camelize}Adapter".constantize.new
    end

    def self.configured?(provider)
      Payments.setting(provider, :secret_key).present?
    end
  end
end
