# Paying an accepted quotation's order: choose a payment method, then go to the provider's checkout.
class Storefront::CheckoutsController < Storefront::BaseController
  rate_limit to: 20, within: 10.minutes, only: :create, by: -> { request.remote_ip },
    with: -> { redirect_to storefront_quote_checkout_path(params[:quote_token]), alert: t("storefront.flash.rate_limited") }
  before_action :set_order

  def show
  end

  def create
    if params[:method_type].in?(Current.store.offline_methods_for(@order.customer))
      return redirect_to storefront_offline_payment_path(start_offline_payment(params[:method_type]).idempotency_key)
    end

    method_type = params[:method_type].presence_in(Payments::GatewayRouter::ONLINE_METHODS) or
      return redirect_to(storefront_quote_checkout_path(@quote_request.public_token), alert: t(".choose_method"))

    adapter = Payments::GatewayRouter.adapter_for(method_type)
    transaction = @order.payment_transactions.create!(store: Current.store, provider: adapter.provider, method_type: method_type,
      amount_halalas: @order.total_halalas)
    adapter.create_checkout(transaction, return_url: storefront_payment_return_url(transaction.idempotency_key))
    raise ActionController::BadRequest, "unexpected checkout url" unless Payments::GatewayRouter.safe_checkout_url?(transaction.checkout_url)

    redirect_to transaction.checkout_url, allow_other_host: true
  rescue Payments::Http::Error => error
    Rails.logger.error("Checkout failed: #{error.message}")
    redirect_to storefront_quote_checkout_path(@quote_request.public_token), alert: t(".provider_unavailable")
  end

  private
    # One open offline arrangement per order: choosing again replaces it.
    def start_offline_payment(method_type)
      PaymentTransaction.transaction do
        @order.payment_transactions.awaiting_offline.update_all(status: "canceled", updated_at: Time.current)
        due_on = (@order.customer.net_terms_days.days.from_now.to_date.iso8601 if method_type == "net_terms")
        @order.payment_transactions.create!(store: Current.store, provider: "offline", method_type: method_type, status: "requires_action",
          amount_halalas: @order.total_halalas, metadata: { due_on: due_on }.compact)
      end
    end

    def set_order
      @quote_request = Current.store.quote_requests.find_by!(public_token: params[:quote_token])
      @order = @quote_request.order or raise ActiveRecord::RecordNotFound
      redirect_to storefront_quote_path(@quote_request.public_token) unless @order.pending_payment?
    end
end
