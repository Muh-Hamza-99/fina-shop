module Inventory
  # The only writer of products.stock_qty. Locks the product row so concurrent orders
  # can't oversell, and records every change in stock_adjustments.
  #
  #   Inventory::AdjustService.call(product: mixer, delta: -3, reason: "order_paid")
  #   Inventory::AdjustService.call(product: mixer, set_to: 120, reason: "manual_count", user: Current.user)
  class AdjustService
    def self.call(...) = new(...).call

    def initialize(product:, reason:, delta: nil, set_to: nil, user: nil)
      raise ArgumentError, "pass exactly one of delta: or set_to:" unless delta.nil? ^ set_to.nil?
      raise ArgumentError, "delta and set_to must be Integers" unless [ delta, set_to ].compact.all?(Integer)

      @product, @reason, @delta, @set_to, @user = product, reason, delta, set_to, user
    end

    # Returns the StockAdjustment, or nil when the quantity didn't change.
    def call
      @product.with_lock do
        current = @product.stock_qty
        quantity_after = @set_to || current + @delta
        raise InsufficientStock, "#{@product.sku}: #{current} in stock, change of #{quantity_after - current}" if quantity_after.negative?
        next if quantity_after == current

        # update_columns: stock moves must not be blocked by unrelated product validations.
        @product.update_columns(stock_qty: quantity_after, updated_at: Time.current)
        adjustment = @product.stock_adjustments.create!(store: @product.store, user: @user, reason: @reason,
          delta: quantity_after - current, quantity_after: quantity_after)
        # Tell the POS, unless the POS is where the change came from.
        unless @reason == "pos_sync"
          PosSync::EventPublisher.publish(@product.store, "inventory.adjusted", sku: @product.external_pos_sku.presence || @product.sku,
            quantity: quantity_after, delta: adjustment.delta, reason: @reason)
        end
        adjustment
      end
    end
  end
end
