module Billing
  # Demo billing: choosing a plan activates it straight away.
  class DemoAdapter
    def start_checkout(store:, plan:, success_url:, cancel_url:)
      SubscriptionSync.call(store, plan: plan.key, status: "active", provider: "demo", current_period_end: 1.month.from_now)
      success_url
    end

    def portal_url(store:, return_url:) = nil
  end
end
