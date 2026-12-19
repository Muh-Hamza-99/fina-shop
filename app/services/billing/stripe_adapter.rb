module Billing
  # Stripe Billing: Checkout in subscription mode to subscribe, the Customer Portal to change card,
  # plan or cancel. Our state only changes from signed webhooks (Billing::StripeWebhookJob).
  class StripeAdapter
    def start_checkout(store:, plan:, success_url:, cancel_url:)
      price = plan.stripe_price or raise ArgumentError, "no Stripe price configured for #{plan.key}"
      customer = store.subscription&.external_customer_id
      session = Stripe::Checkout::Session.create({
        mode: "subscription", line_items: [ { price: price, quantity: 1 } ],
        client_reference_id: store.id.to_s, success_url: success_url, cancel_url: cancel_url,
        **(customer ? { customer: customer } : { customer_email: store.users.find_by(role: "owner")&.email_address }),
        subscription_data: { metadata: { store_id: store.id, plan: plan.key } }, metadata: { store_id: store.id, plan: plan.key }
      }, opts)
      session.url
    end

    def portal_url(store:, return_url:)
      customer = store.subscription&.external_customer_id or return
      Stripe::BillingPortal::Session.create({ customer: customer, return_url: return_url }, opts).url
    end

    private
      def opts = { api_key: Billing.stripe_key }
  end
end
