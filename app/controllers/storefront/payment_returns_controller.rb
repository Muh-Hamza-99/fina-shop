# Where a provider's checkout sends the buyer back. The URL only identifies our transaction; the
# result always comes from asking the provider (the webhook may already have settled it).
class Storefront::PaymentReturnsController < Storefront::BaseController
  def show
    transaction = Current.store.payment_transactions.find_by!(idempotency_key: params[:key])
    quote = transaction.order.quote_request

    if transaction.requires_action? && transaction.provider != "demo"
      verdict = Payments::GatewayRouter.adapter_named(transaction.provider).verify(transaction)
      return redirect_to(storefront_quote_checkout_path(quote.public_token), alert: t(".not_completed")) if verdict[:pending]

      Payments::SettleOrderService.call(transaction, verdict: verdict)
    end

    if transaction.reload.paid?
      redirect_to storefront_quote_path(quote.public_token), notice: t(".paid")
    else
      redirect_to storefront_quote_checkout_path(quote.public_token), alert: t(".declined")
    end
  rescue Payments::Http::Error => error
    Rails.logger.error("Payment verification failed: #{error.message}")
    redirect_to storefront_quote_path(quote.public_token), alert: t(".checking")
  end
end
