# Fulfill or cancel an order from its quote request page.
class Admin::OrderActionsController < Admin::BaseController
  before_action :set_order

  def fulfill
    Orders::FulfillService.call(@order)
    redirect_to admin_quote_request_path(@order.quote_request), notice: t(".fulfilled")
  rescue Payments::Http::Error => error
    Rails.logger.error("Capture failed for #{@order.number}: #{error.message}")
    redirect_to admin_quote_request_path(@order.quote_request), alert: t(".capture_failed")
  end

  def cancel
    Orders::CancelService.call(@order)
    redirect_to admin_quote_request_path(@order.quote_request), notice: t(".canceled")
  rescue Payments::Http::Error => error
    Rails.logger.error("Refund failed for #{@order.number}: #{error.message}")
    redirect_to admin_quote_request_path(@order.quote_request), alert: t(".refund_failed")
  end

  # The merchant received the bank transfer / cash / net-terms payment.
  def confirm_payment
    transaction = @order.payment_transactions.awaiting_offline.order(:created_at).last or raise ActiveRecord::RecordNotFound
    transaction.update!(metadata: transaction.metadata.merge("confirmed_by" => Current.user.id))
    Payments::SettleOrderService.call(transaction, verdict: { status: "paid", amount_halalas: transaction.amount_halalas, currency: "SAR",
      raw: { confirmed_by: Current.user.email_address, confirmed_at: Time.current.iso8601 } })
    redirect_to admin_quote_request_path(@order.quote_request), notice: t(".confirmed")
  end

  private
    def set_order
      @order = Current.store.orders.find_by!(number: params[:order_id])
    end
end
