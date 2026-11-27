require "test_helper"

class Admin::ProductsControllerTest < ActionDispatch::IntegrationTest
  setup do
    host! Hosts.admin_host
    sign_in_as users(:elshohail_owner)
  end

  test "creates a product with a SAR price and a photo, then removes the photo" do
    assert_difference -> { Product.count } do
      post admin_products_path, params: { product: {
        sku: "ov-2", name_ar: "فرن بيتزا", category_id: categories(:commercial_ovens).id, base_price: "3,200.75",
        min_order_qty: 1, status: "active", images: [ fixture_file_upload("product.png", "image/png") ]
      } }
    end
    assert_redirected_to admin_products_path

    product = Product.last
    assert_equal stores(:elshohail), product.store
    assert_equal 320_075, product.base_price_halalas
    assert product.images.attached?

    # Unticked photos aren't sent back, so they're removed.
    patch admin_product_path(product), params: { product: { images: [ "" ] } }
    assert_not product.reload.images.attached?
  end

  test "adds, replaces and removes volume tiers from the form" do
    product = products(:mixer)
    patch admin_product_path(product), params: { product: { price_tiers_attributes: {
      "0" => { min_quantity: "5", unit_price: "4,200" }, "1" => { min_quantity: "15", unit_price: "3,900" }
    } } }
    assert_redirected_to admin_products_path
    assert_equal [ [ 5, 420_000 ], [ 15, 390_000 ] ], product.price_tiers.pluck(:min_quantity, :unit_price_halalas)

    # Removing the 5+ tier and adding a new 5+ tier in the same submit relies on the deferred unique constraint.
    five, fifteen = product.price_tiers.to_a
    patch admin_product_path(product), params: { product: { price_tiers_attributes: {
      "0" => { id: five.id, _destroy: "1" }, "1" => { id: fifteen.id, _destroy: "1" }, "2" => { min_quantity: "5", unit_price: "4,100" }
    } } }
    assert_equal [ [ 5, 410_000 ] ], product.price_tiers.reload.pluck(:min_quantity, :unit_price_halalas)
  end

  test "publishing without a price or category re-renders the form" do
    patch admin_product_path(products(:oven_draft)), params: { product: { status: "active" } }
    assert_response :unprocessable_entity
    assert_select "#base_price_error"
    assert_select "#category_id_error"
    assert products(:oven_draft).reload.draft?
  end

  test "searches by name or SKU" do
    get admin_products_path, params: { q: "mx-" }
    assert_select "#products tbody tr", 1
  end

  test "another store's products are not reachable" do
    other = products(:bare_juice)
    get edit_admin_product_path(other)
    assert_response :not_found
    delete admin_product_path(other)
    assert_response :not_found
    assert Product.exists?(other.id)
  end
end
