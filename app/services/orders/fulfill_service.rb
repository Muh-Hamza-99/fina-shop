# Marks a paid order fulfilled (delivered to the buyer). Payments that are only authorized
# (Tabby) are captured first; if a capture fails the order stays paid so it can be retried.
module Orders
  class FulfillService
    def self.call(order)
      raise ArgumentError, "order #{order.number} isn't paid" unless order.paid?

      order.payment_transactions.where(status: "paid", provider: "tabby").each do |transaction|
        next if transaction.metadata["captured_at"]

        Payments::GatewayRouter.adapter_named(transaction.provider).capture(transaction)
        transaction.update!(metadata: transaction.metadata.merge("captured_at" => Time.current.iso8601))
      end
      order.update!(status: "fulfilled")
    end
  end
end
