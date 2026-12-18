module Payments
  # Settles the transaction a payment webhook is about, using the provider's own answer.
  class WebhookJob < ApplicationJob
    queue_as :default
    retry_on Http::Error, wait: :polynomially_longer, attempts: 8

    def perform(event)
      return if event.processed_at

      transaction = PaymentTransaction.find_by(provider: event.provider, external_id: external_id(event))
      if transaction&.requires_action?
        verdict = GatewayRouter.adapter_named(event.provider).verify(transaction)
        SettleOrderService.call(transaction, verdict: verdict) unless verdict[:pending]
      end
      event.update!(processed_at: Time.current)
    end

    private
      def external_id(event)
        case event.provider
        when "moyasar" then event.payload.dig("data", "invoice_id")
        when "tabby" then event.payload["id"]
        when "fina_pay" then event.payload.dig("data", "payment_link_id")
        end
      end
  end
end
