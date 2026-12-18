# Instructions for an offline payment (bank transfer details, cash on delivery, net terms due date),
# and the bank transfer receipt upload. The merchant confirms the payment from the admin.
class Storefront::OfflinePaymentsController < Storefront::BaseController
  before_action :set_transaction

  def show
  end

  def update
    if @transaction.method_type == "bank_transfer" && @transaction.update(receipt: params.dig(:payment_transaction, :receipt))
      redirect_to storefront_offline_payment_path(@transaction.idempotency_key), notice: t(".receipt_uploaded")
    else
      render :show, status: :unprocessable_entity
    end
  end

  private
    def set_transaction
      @transaction = Current.store.payment_transactions.find_by!(provider: "offline", idempotency_key: params[:key])
      @order = @transaction.order
      @quote_request = @order.quote_request
    end
end
