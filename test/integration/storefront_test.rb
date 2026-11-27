require "test_helper"

class StorefrontTest < ActionDispatch::IntegrationTest
  setup do
    host! Hosts.store_host(stores(:elshohail))
    @mixer = products(:mixer) # active, 4,500.00, MOQ 2, in Mixers
    @mixer.price_tiers.create!(min_quantity: 5, unit_price_halalas: 420_000)
  end

  test "lists only this store's visible products" do
    get storefront_root_path
    assert_select "#products a[href=?]", storefront_product_path(@mixer)
    assert_select "#products a[href=?]", storefront_product_path(products(:oven_draft)), count: 0
    assert_select "#products a[href=?]", storefront_product_path(products(:bare_juice)), count: 0
  end

  test "product page shows price, MOQ and tier bands" do
    get storefront_product_path(@mixer, locale: "en")
    assert_select "#pricing", text: /4,500\.00/
    assert_select "#price_tiers tbody tr", 2 # 2–4 at base, 5+ at the tier
    assert_select "#price_tiers", text: /4,200\.00/
  end

  test "hidden prices are not in the page at all" do
    @mixer.update!(show_price: false)

    get storefront_product_path(@mixer)
    assert_no_match(/4,500|4,200|450000|420000/, response.body)
    assert_select "#pricing", text: /#{I18n.t("storefront.shared.price_on_request", locale: :ar)}/

    get storefront_root_path
    assert_no_match(/4,500|4,200/, response.body)
  end

  test "drafts, hidden categories and other stores' products are 404s" do
    get storefront_product_path(products(:oven_draft))
    assert_response :not_found
    get storefront_product_path(products(:bare_juice))
    assert_response :not_found

    categories(:mixers).update!(active: false)
    get storefront_product_path(@mixer)
    assert_response :not_found
    get storefront_category_path(categories(:mixers))
    assert_response :not_found
  end

  test "category pages include products from subcategories" do
    @mixer.update!(category: categories(:commercial_ovens))
    get storefront_category_path(categories(:ovens))
    assert_select "#products a[href=?]", storefront_product_path(@mixer)
  end
end
