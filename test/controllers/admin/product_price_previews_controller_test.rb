require "test_helper"

class Admin::ProductPricePreviewsControllerTest < ActionDispatch::IntegrationTest
  setup do
    host! Hosts.admin_host
    sign_in_as users(:elshohail_owner)
  end

  test "prices a quantity with the form's unsaved base price and tiers, ignoring removed tiers" do
    post price_preview_admin_products_path, as: :turbo_stream, params: { preview_quantity: "6", product: {
      base_price: "4,500", min_order_qty: "2", price_tiers_attributes: {
        "0" => { min_quantity: "5", unit_price: "4,200" },
        "1" => { id: "123", min_quantity: "3", unit_price: "1", _destroy: "1" }
      }
    } }

    assert_response :success
    assert_select "turbo-stream[action=replace][target=price_preview]"
    assert_select "#preview_unit_price", Halalas.format(420_000, locale: :ar)
    assert_select "#preview_total", Halalas.format(2_898_000, locale: :ar) # 6 × 4,200 + 15% VAT
  end

  test "shows pricing errors instead of a preview" do
    post price_preview_admin_products_path, as: :turbo_stream, params: { preview_quantity: "6", product: {
      base_price: "100", price_tiers_attributes: { "0" => { min_quantity: "5", unit_price: "200" } }
    } }

    assert_select "#price_preview .text-red-600", I18n.t("activerecord.errors.models.product.attributes.price_tiers.must_decrease", locale: :ar)
  end
end
