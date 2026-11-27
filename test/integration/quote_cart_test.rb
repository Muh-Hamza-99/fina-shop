require "test_helper"

class QuoteCartFlowTest < ActionDispatch::IntegrationTest
  setup do
    host! Hosts.store_host(stores(:elshohail))
    @mixer = products(:mixer) # 4,500.00, MOQ 2
    @mixer.price_tiers.create!(min_quantity: 5, unit_price_halalas: 420_000)
  end

  test "adding from the product page, then re-pricing in the cart" do
    post storefront_cart_items_path, params: { product_id: @mixer.id, quantity: 2 }, as: :turbo_stream
    assert_select "turbo-stream[target=cart_count]"

    get storefront_cart_path(locale: "en")
    assert_select "#cart_total", Halalas.format(1_035_000, locale: :en) # 2 × 4,500 + VAT

    patch storefront_cart_item_path(@mixer), params: { quantity: 5 }, as: :turbo_stream
    assert_select "turbo-stream[target=quote_cart] #cart_total", Halalas.format(2_415_000, locale: :en) # 5 × 4,200 + VAT
  end

  test "flags quantities below the MOQ" do
    post storefront_cart_items_path, params: { product_id: @mixer.id, quantity: 1 }
    get storefront_cart_path
    assert_select "##{ActionView::RecordIdentifier.dom_id(@mixer, :cart_line)}", text: /#{I18n.t("storefront.carts.cart.below_moq", count: 2, locale: :ar)}/
  end

  test "hidden prices and totals never appear in the cart" do
    @mixer.update!(show_price: false)
    post storefront_cart_items_path, params: { product_id: @mixer.id, quantity: 6 }

    get storefront_cart_path
    assert_no_match(/4,500|4,200|25,200|28,980/, response.body)
    assert_select "#cart_total", count: 0
  end

  test "quick order adds many products, ignoring other stores' and invisible ones" do
    oven = products(:oven_draft)
    oven.update!(status: "active", category: categories(:ovens), base_price_halalas: 100_000)

    post storefront_cart_items_path, params: { items: {
      @mixer.id => "3", oven.id => "2", products(:bare_juice).id => "5", products(:mixer).id.succ * 1000 => "1"
    } }
    assert_redirected_to storefront_cart_path

    get storefront_cart_path
    assert_select "#cart_lines li", 2
  end
end
