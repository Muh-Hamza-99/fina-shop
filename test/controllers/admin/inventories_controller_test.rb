require "test_helper"

class Admin::InventoriesControllerTest < ActionDispatch::IntegrationTest
  setup do
    host! Hosts.admin_host
    sign_in_as users(:elshohail_owner)
    @mixer, @oven = products(:mixer), products(:oven_draft)
  end

  def row(product, stock_qty: product.stock_qty, min_order_qty: product.min_order_qty)
    { stock_qty: stock_qty.to_s, min_order_qty: min_order_qty.to_s,
      stock_qty_was: product.stock_qty.to_s, min_order_qty_was: product.min_order_qty.to_s }
  end

  test "saves changed rows, logs stock as a manual count, and skips unchanged rows" do
    patch admin_inventory_path, params: { products: {
      @mixer.id => row(@mixer, stock_qty: 40, min_order_qty: 3),
      @oven.id => row(@oven)
    } }

    assert_redirected_to admin_inventory_path
    assert_equal [ 40, 3 ], [ @mixer.reload.stock_qty, @mixer.min_order_qty ]
    adjustment = @mixer.stock_adjustments.sole
    assert_equal [ "manual_count", users(:elshohail_owner) ], [ adjustment.reason, adjustment.user ]
    assert_empty @oven.stock_adjustments
  end

  test "a bad row fails on its own while the others are saved" do
    patch admin_inventory_path, params: { products: {
      @mixer.id => row(@mixer, stock_qty: 12),
      @oven.id => row(@oven, stock_qty: -5)
    } }

    assert_response :unprocessable_entity
    assert_equal 12, @mixer.reload.stock_qty
    assert_equal 0, @oven.reload.stock_qty
    assert_select "##{ActionView::RecordIdentifier.dom_id(@oven, :inventory)}", text: /#{I18n.t("admin.inventories.update.invalid_stock", locale: :ar)}/
    assert_select "input[name=?][value=?]", "products[#{@oven.id}][stock_qty]", "-5"
  end

  test "ignores another store's products" do
    other = products(:bare_juice)
    patch admin_inventory_path, params: { products: { other.id => row(other, stock_qty: 99) } }
    assert_equal 0, other.reload.stock_qty
  end
end
