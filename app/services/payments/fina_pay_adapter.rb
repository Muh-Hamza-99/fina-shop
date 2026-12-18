module Payments
  # Fina Pay, written against our expected contract until Fina publishes its API spec; only this file
  # and the webhook signature check should need to change. Settings (payments.fina_pay.* or FINA_PAY_*):
  # secret_key, webhook_secret, base_url (default https://api.pay.fina.sa).
  #
  #   POST /v1/payment_links       { amount_halalas, currency, reference, description, return_url, metadata }
  #                                -> { id, checkout_url, status: "pending" }
  #   GET  /v1/payment_links/:id   -> { id, status: pending|paid|failed|expired, amount_halalas, currency }
  #   POST /v1/payment_links/:id/refunds { amount_halalas }
  #   Webhook: POST with X-Fina-Signature: sha256=HMAC-SHA256(webhook_secret, body),
  #            body { id, type: "payment_link.paid", data: { payment_link_id } }
  class FinaPayAdapter
    DEFAULT_BASE_URL = "https://api.pay.fina.sa"

    def self.base_url = Payments.setting(:fina_pay, :base_url).presence || DEFAULT_BASE_URL

    def provider = "fina_pay"

    def create_checkout(transaction, return_url:)
      order = transaction.order
      link = Http.request(:post, "#{self.class.base_url}/v1/payment_links", headers: auth, body: {
        amount_halalas: transaction.amount_halalas, currency: "SAR", reference: order.number,
        description: "#{order.store.name(:en)} · #{order.number}", return_url: return_url,
        metadata: { store: order.store.subdomain, transaction: transaction.idempotency_key }
      })
      transaction.update!(external_id: link["id"], checkout_url: link["checkout_url"], status: "requires_action", raw_response: link)
    end

    def verify(transaction, **)
      link = Http.request(:get, "#{self.class.base_url}/v1/payment_links/#{transaction.external_id}", headers: auth)
      { status: link["status"] == "paid" ? "paid" : "failed", amount_halalas: link["amount_halalas"].to_i, currency: link["currency"],
        raw: link, pending: link["status"] == "pending" }
    end

    def refund(transaction)
      Http.request(:post, "#{self.class.base_url}/v1/payment_links/#{transaction.external_id}/refunds", headers: auth,
        body: { amount_halalas: transaction.amount_halalas })
    end

    private
      def auth = { "Authorization" => "Bearer #{Payments.setting(:fina_pay, :secret_key)}" }
  end
end
