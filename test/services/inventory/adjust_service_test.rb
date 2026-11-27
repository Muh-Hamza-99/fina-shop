require "test_helper"

class Inventory::AdjustServiceTest < ActiveSupport::TestCase
  setup { @product = products(:mixer) }

  test "applies changes and counts, and records each one" do
    Inventory::AdjustService.call(product: @product, set_to: 10, reason: "manual_count", user: users(:elshohail_owner))
    adjustment = Inventory::AdjustService.call(product: @product, delta: -3, reason: "order_paid")

    assert_equal 7, @product.reload.stock_qty
    assert_equal [ [ 10, 10, "manual_count" ], [ -3, 7, "order_paid" ] ],
      @product.stock_adjustments.order(:id).pluck(:delta, :quantity_after, :reason)
    assert_equal stores(:elshohail), adjustment.store
  end

  test "refuses to go below zero and changes nothing" do
    assert_raises(Inventory::InsufficientStock) { Inventory::AdjustService.call(product: @product, delta: -1, reason: "order_paid") }
    assert_equal 0, @product.reload.stock_qty
    assert_empty @product.stock_adjustments
  end

  test "requires exactly one of delta or set_to" do
    assert_raises(ArgumentError) { Inventory::AdjustService.call(product: @product, reason: "manual_count") }
    assert_raises(ArgumentError) { Inventory::AdjustService.call(product: @product, delta: 1, set_to: 2, reason: "manual_count") }
  end
end

# Real concurrent transactions need committed data, so this runs outside the per-test transaction.
class Inventory::AdjustServiceConcurrencyTest < ActiveSupport::TestCase
  self.use_transactional_tests = false

  setup do
    @product = products(:mixer)
    Inventory::AdjustService.call(product: @product, set_to: 3, reason: "manual_count")
  end

  teardown do
    @product.stock_adjustments.delete_all
    @product.update_columns(stock_qty: 0)
  end

  test "concurrent orders never oversell" do
    results = Array.new(5) do
      Thread.new do
        ActiveRecord::Base.connection_pool.with_connection do
          Inventory::AdjustService.call(product: Product.find(@product.id), delta: -1, reason: "order_paid")
          :sold
        rescue Inventory::InsufficientStock
          :out_of_stock
        end
      end
    end.map(&:value)

    assert_equal 3, results.count(:sold)
    assert_equal 2, results.count(:out_of_stock)
    assert_equal 0, @product.reload.stock_qty
  end
end
