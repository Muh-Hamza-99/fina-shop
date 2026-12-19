class Admin::BillingsController < Admin::BaseController
  def show
    @store = Current.store
  end

  def subscribe
    plan = Plan.paid.find { |candidate| candidate.key == params[:plan] } or return redirect_to(admin_billing_path)
    url = Billing.adapter.start_checkout(store: Current.store, plan: plan,
      success_url: admin_billing_url(subscribed: plan.key), cancel_url: admin_billing_url)
    redirect_to url, allow_other_host: true
  rescue Stripe::StripeError, ArgumentError => error
    Rails.logger.error("Subscription checkout failed: #{error.message}")
    redirect_to admin_billing_path, alert: t(".failed")
  end

  def portal
    url = Billing.adapter.portal_url(store: Current.store, return_url: admin_billing_url)
    url ? redirect_to(url, allow_other_host: true) : redirect_to(admin_billing_path)
  rescue Stripe::StripeError => error
    Rails.logger.error("Billing portal failed: #{error.message}")
    redirect_to admin_billing_path, alert: t(".failed")
  end
end
