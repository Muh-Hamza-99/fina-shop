module Payments
  # Tabby (pay later in installments). We open a checkout session for the exact order amount and send
  # the buyer to Tabby's page; on return or webhook we read the payment from Tabby. An AUTHORIZED
  # payment pays the order; Tabby only transfers the money once it's captured, which happens when the
  # merchant marks the order fulfilled. Settings: payments.tabby.{secret_key,merchant_code,webhook_secret}.
  class TabbyAdapter
    API = "https://api.tabby.ai/api/v2"
    PAID = %w[AUTHORIZED CLOSED].freeze

    def provider = "tabby"

    def create_checkout(transaction, return_url:)
      order = transaction.order
      session = Http.request(:post, "#{API}/checkout", headers: auth, body: {
        payment: {
          amount: amount(transaction.amount_halalas), currency: "SAR", description: order.number,
          buyer: { phone: order.customer.phone, name: order.customer.name.to_s, email: order.customer.email.to_s },
          order: { reference_id: order.number, items: order.items.map { |item| line(item) } }
        },
        lang: "ar", merchant_code: Payments.setting(:tabby, :merchant_code),
        merchant_urls: { success: return_url, cancel: return_url, failure: return_url }
      })
      url = session.dig("configuration", "available_products", "installments", 0, "web_url")
      raise Http::Error, "Tabby rejected the session (#{session["status"]})" if url.blank?

      transaction.update!(external_id: session.dig("payment", "id"), checkout_url: url, status: "requires_action", raw_response: session)
    end

    def verify(transaction, **)
      payment = Http.request(:get, "#{API}/payments/#{transaction.external_id}", headers: auth)
      status = payment["status"].to_s.upcase
      { status: PAID.include?(status) ? "paid" : "failed", amount_halalas: halalas(payment["amount"]), currency: payment["currency"],
        raw: payment, pending: status == "CREATED" }
    end

    def capture(transaction)
      Http.request(:post, "#{API}/payments/#{transaction.external_id}/captures", headers: auth,
        body: { amount: amount(transaction.amount_halalas), reference_id: "#{transaction.order.number}-capture" })
    end

    # Before capture the authorization is closed (released); after capture the money is refunded.
    def refund(transaction)
      if transaction.metadata["captured_at"]
        Http.request(:post, "#{API}/payments/#{transaction.external_id}/refunds", headers: auth,
          body: { amount: amount(transaction.amount_halalas), reference_id: "#{transaction.order.number}-refund" })
      else
        Http.request(:post, "#{API}/payments/#{transaction.external_id}/close", headers: auth)
      end
    end

    private
      def auth = { "Authorization" => "Bearer #{Payments.setting(:tabby, :secret_key)}" }

      def amount(halalas) = format("%.2f", halalas / 100r)
      def halalas(amount) = (BigDecimal(amount.to_s) * 100).to_i

      def line(item)
        { title: item.name, quantity: item.quantity, unit_price: amount(item.unit_price_halalas), reference_id: item.sku_snapshot.to_s, category: "General" }
      end
  end
end
