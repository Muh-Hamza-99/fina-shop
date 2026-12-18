module Payments
  # Simulates any online rail for demos: the checkout page lets you approve (mada 3-D Secure,
  # Tabby, Fina Pay…) or decline, and verification reports what you picked.
  class DemoAdapter
    OUTCOMES = %w[approve decline].freeze

    def provider = "demo"

    def create_checkout(transaction, return_url:)
      transaction.update!(external_id: "demo_#{SecureRandom.hex(10)}", status: "requires_action",
        checkout_url: return_url, raw_response: { simulated: true })
    end

    # Returns what the provider says about the payment: { status:, amount_halalas:, currency: }.
    def verify(transaction, outcome:)
      raise ArgumentError, "unknown demo outcome #{outcome}" unless OUTCOMES.include?(outcome)

      { status: outcome == "approve" ? "paid" : "failed", amount_halalas: transaction.amount_halalas, currency: "SAR",
        raw: { simulated: true, outcome: outcome } }
    end
  end
end
