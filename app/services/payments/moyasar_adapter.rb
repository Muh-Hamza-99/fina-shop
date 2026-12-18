module Payments
  # Moyasar (mada, Apple Pay, STC Pay, cards) through a hosted invoice: we create an invoice for the
  # exact order amount and send the buyer to its checkout page; after 3-D Secure they come back to
  # return_url and Moyasar also calls our webhook. Either way we re-read the invoice from the API
  # and only trust that. Settings: payments.moyasar.{secret_key,webhook_secret}.
  class MoyasarAdapter
    API = "https://api.moyasar.com/v1"

    def provider = "moyasar"

    def create_checkout(transaction, return_url:)
      order = transaction.order
      invoice = Http.request(:post, "#{API}/invoices", basic_auth: auth, body: {
        amount: transaction.amount_halalas, currency: "SAR",
        description: "#{order.store.name(:en)} · #{order.number}",
        success_url: return_url, back_url: return_url,
        metadata: { transaction_id: transaction.id, idempotency_key: transaction.idempotency_key }
      })
      transaction.update!(external_id: invoice["id"], checkout_url: invoice["url"], status: "requires_action", raw_response: invoice)
    end

    def verify(transaction, **)
      invoice = Http.request(:get, "#{API}/invoices/#{transaction.external_id}", basic_auth: auth)
      { status: invoice["status"] == "paid" ? "paid" : "failed", amount_halalas: invoice["amount"].to_i, currency: invoice["currency"], raw: invoice,
        pending: invoice["status"].in?(%w[initiated]) }
    end

    # Refunds each paid payment on the invoice in full.
    def refund(transaction)
      invoice = Http.request(:get, "#{API}/invoices/#{transaction.external_id}", basic_auth: auth)
      Array(invoice["payments"]).select { |payment| payment["status"] == "paid" }.each do |payment|
        Http.request(:post, "#{API}/payments/#{payment["id"]}/refund", basic_auth: auth, body: { amount: payment["amount"] })
      end
    end

    private
      def auth = [ Payments.setting(:moyasar, :secret_key), "" ]
  end
end
