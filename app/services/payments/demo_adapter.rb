module Payments
  # Simulates any online rail for demos: the checkout page lets you approve (mada 3-D Secure,
  # Tabby, Fina Pay…) or decline, and verification reports what you picked.
  class DemoAdapter
    OUTCOMES = %w[approve decline].freeze

    def provider = "demo"

    # The checkout is our own simulated payment page (return_url is unused: it settles directly).
    def create_checkout(transaction, return_url: nil)
      external_id = "demo_#{SecureRandom.hex(10)}"
      transaction.update!(external_id: external_id, status: "requires_action", raw_response: { simulated: true },
        checkout_url: Rails.application.routes.url_helpers.storefront_demo_payment_path(external_id))
    end

    # Returns what the provider says about the payment: { status:, amount_halalas:, currency: }.
    def verify(transaction, outcome:)
      raise ArgumentError, "unknown demo outcome #{outcome}" unless OUTCOMES.include?(outcome)

      { status: outcome == "approve" ? "paid" : "failed", amount_halalas: transaction.amount_halalas, currency: "SAR",
        raw: { simulated: true, outcome: outcome } }
    end
  end
end
