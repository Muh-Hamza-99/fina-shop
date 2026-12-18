# Simulated provider checkout for demos: approve or decline, then settle like a real return.
class Storefront::DemoPaymentsController < Storefront::BaseController
  before_action :set_transaction

  def show
  end

  def update
    verdict = Payments::DemoAdapter.new.verify(@transaction, outcome: params[:outcome].to_s)
    result = Payments::SettleOrderService.call(@transaction, verdict: verdict)
    quote = @transaction.order.quote_request

    if result.paid?
      redirect_to storefront_quote_path(quote.public_token), notice: t(".paid")
    else
      redirect_to storefront_quote_checkout_path(quote.public_token), alert: t(".declined")
    end
  rescue ArgumentError
    head :bad_request
  end

  private
    def set_transaction
      @transaction = Current.store.payment_transactions.find_by!(provider: "demo", external_id: params[:external_id])
      redirect_to storefront_quote_path(@transaction.order.quote_request.public_token) unless @transaction.requires_action?
    end
end
