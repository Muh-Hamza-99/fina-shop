module Billing
  # Applies the provider's view of a subscription to our records. Events older than the last one
  # applied are ignored, so webhooks arriving out of order can't roll a store back.
  #
  #   Billing::SubscriptionSync.call(store, plan: "growth", status: "active", provider: "stripe", at: event_time, ...)
  module SubscriptionSync
    STATUSES = { "active" => "active", "trialing" => "active", "past_due" => "past_due", "unpaid" => "past_due",
                 "canceled" => "canceled", "incomplete_expired" => "canceled" }.freeze

    def self.call(store, provider:, status:, at: Time.current, plan: nil, **attributes)
      status = STATUSES[status.to_s] or return
      Store.transaction do
        subscription = StoreSubscription.lock.find_or_initialize_by(store: store)
        return if subscription.last_event_at && at < subscription.last_event_at

        subscription.assign_attributes(attributes.compact.merge(provider: provider, last_event_at: at))
        subscription.plan = plan if plan
        subscription.save!
        # Only the status: billing must not be blocked by unrelated store validations.
        store.update_columns(subscription_status: status, updated_at: Time.current)
      end
    end
  end
end
