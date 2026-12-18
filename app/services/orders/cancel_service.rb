# Cancels an order. Paid online payments are refunded (or released, for uncaptured Tabby) through
# their provider and the stock taken at payment goes back. Raises Payments::Http::Error if the
# provider refuses, leaving the order as it was.
module Orders
  class CancelService
    def self.call(order)
      raise ArgumentError, "order #{order.number} can't be canceled" if order.canceled? || order.fulfilled?

      paid = order.payment_transactions.where(status: "paid")
      paid.where.not(provider: "demo").each { |transaction| Payments::GatewayRouter.adapter_named(transaction.provider).refund(transaction) }

      Order.transaction do
        if order.paid?
          paid.update_all(status: "refunded", updated_at: Time.current)
          order.items.each do |item|
            Inventory::AdjustService.call(product: item.product, delta: item.quantity, reason: "order_canceled") if item.product
          end
        end
        order.update!(status: "canceled")
      end
    end
  end
end
