# Paying an accepted quotation's order: choose a payment method, then go to the provider's checkout.
class Storefront::CheckoutsController < Storefront::BaseController
  before_action :set_order

  def show
  end

  def create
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
    def set_order
      @quote_request = Current.store.quote_requests.find_by!(public_token: params[:quote_token])
      @order = @quote_request.order or raise ActiveRecord::RecordNotFound
      redirect_to storefront_quote_path(@quote_request.public_token) unless @order.pending_payment?
    end
end
