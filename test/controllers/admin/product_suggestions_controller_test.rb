require "test_helper"

class Admin::ProductSuggestionsControllerTest < ActionDispatch::IntegrationTest
  setup do
    Ai::StubClient.reset!
    host! Hosts.admin_host
    sign_in_as users(:elshohail_owner)
  end

  test "suggests descriptions and keeps only sensible tiers" do
    Ai::StubClient.responses << { description_ar: "خلاط عجين للمخابز.", description_en: "A dough mixer for bakeries.", tier_note: "",
      tiers: [ { min_quantity: 5, unit_price: 4300 }, { min_quantity: 10, unit_price: 4400 }, { min_quantity: 20, unit_price: 4100 } ] }

    post suggestion_admin_products_path, params: { product: { name_ar: "خلاط عجين", base_price: "4,500", min_order_qty: 2 } },
      headers: { "Accept" => "text/vnd.turbo-stream.html" }

    assert_response :success
    assert_includes response.body, "A dough mixer for bakeries."
    assert_includes Ai::StubClient.requests.last[:prompt], "4500.00"
    tiers = JSON.parse(Nokogiri::HTML(response.body).at("[data-ai-suggest-tiers-param]")["data-ai-suggest-tiers-param"])
    assert_equal [ [ 5, "4300.00" ], [ 20, "4100.00" ] ], tiers.map { |tier| tier.values_at("min_quantity", "unit_price") }
  end
end
