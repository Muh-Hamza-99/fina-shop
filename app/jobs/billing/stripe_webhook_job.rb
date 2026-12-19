module Billing
  # Applies a Stripe Billing event to the store's subscription.
  class StripeWebhookJob < ApplicationJob
    queue_as :default

    def perform(event)
      return if event.processed_at

      payload = event.payload
      object = payload.dig("data", "object") || {}
      at = Time.zone.at(payload["created"].to_i)

      case payload["type"]
      when "checkout.session.completed"
        store = Store.find_by(id: object["client_reference_id"])
        SubscriptionSync.call(store, provider: "stripe", status: "active", at: at, plan: object.dig("metadata", "plan"),
          external_customer_id: object["customer"], external_subscription_id: object["subscription"]) if store
      when "customer.subscription.created", "customer.subscription.updated", "customer.subscription.deleted"
        sync_subscription(object, at)
      when "invoice.payment_failed"
        subscription = StoreSubscription.find_by(external_subscription_id: invoice_subscription(object))
        SubscriptionSync.call(subscription.store, provider: "stripe", status: "past_due", at: at) if subscription
      end
      event.update!(processed_at: Time.current)
    end

    private
      def sync_subscription(object, at)
        store = Store.find_by(id: object.dig("metadata", "store_id")) ||
                StoreSubscription.find_by(external_subscription_id: object["id"])&.store
        return unless store

        item = object.dig("items", "data", 0) || {}
        period_end = object["current_period_end"] || item["current_period_end"]
        SubscriptionSync.call(store, provider: "stripe", status: object["status"], at: at,
          plan: object.dig("metadata", "plan") || plan_for_price(item.dig("price", "id")),
          external_customer_id: object["customer"], external_subscription_id: object["id"],
          current_period_end: period_end && Time.zone.at(period_end), cancel_at_period_end: object["cancel_at_period_end"])
      end

      def plan_for_price(price_id) = Plan.paid.find { |plan| price_id && plan.stripe_price == price_id }&.key

      def invoice_subscription(invoice)
        invoice["subscription"] || invoice.dig("parent", "subscription_details", "subscription")
      end
  end
end
