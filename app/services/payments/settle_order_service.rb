module Payments
  # Records a provider's verdict on a payment, idempotently. A paid result must match the order's
  # amount and currency exactly; then the transaction and order become paid, stock is taken out
  # and the quote is converted. Repeating it (redirect + webhook) changes nothing.
  #
  #   Payments::SettleOrderService.call(transaction, verdict: { status: "paid", amount_halalas: 2_898_000, currency: "SAR", raw: {...} })
  class SettleOrderService
    Result = Data.define(:status, :error) do
      def paid? = status == "paid"
    end

    def self.call(...) = new(...).call

    def initialize(transaction, verdict:)
      @transaction, @verdict = transaction, verdict
    end

    def call
      result = PaymentTransaction.transaction do
        @transaction.lock!
        order = @transaction.order.lock!
        next Result.new(status: @transaction.status, error: nil) if @transaction.paid? || @transaction.failed?
        next fail!(:already_paid) if order.paid?

        if @verdict[:status] != "paid"
          @transaction.update!(status: "failed", raw_response: @verdict[:raw].to_h)
          next Result.new(status: "failed", error: nil)
        end
        next fail!(:amount_mismatch) unless @verdict[:amount_halalas] == order.total_halalas && @verdict[:currency] == "SAR"

        settle(order)
        Result.new(status: "paid", error: nil)
      end
      Quotes::Broadcaster.changed(@transaction.order.quote_request) if result.paid? && @transaction.order.quote_request
      result
    end

    private
      def settle(order)
        now = Time.current
        @transaction.update!(status: "paid", paid_at: now, raw_response: @verdict[:raw].to_h)
        order.update!(status: "paid", paid_at: now)
        take_stock(order)

        if (quote_request = order.quote_request)&.accepted?
          Quotes::TransitionService.call(quote_request, :convert, actor: "system", metadata: { order: order.number })
        end
      end

      # The money is in, so the order stands even if stock ran out meanwhile: take what's left and flag it.
      def take_stock(order)
        order.items.each do |item|
          next unless item.product

          Inventory::AdjustService.call(product: item.product, delta: -item.quantity, reason: "order_paid")
        rescue Inventory::InsufficientStock
          Inventory::AdjustService.call(product: item.product, set_to: 0, reason: "order_paid")
          order.update!(metadata: order.metadata.merge("stock_short" => true))
        end
      end

      def fail!(error)
        @transaction.update!(status: "failed", metadata: @transaction.metadata.merge("error" => error.to_s), raw_response: @verdict[:raw].to_h)
        Result.new(status: "failed", error: error)
      end
  end
end
