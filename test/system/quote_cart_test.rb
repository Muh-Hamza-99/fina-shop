require "application_system_test_case"

class QuoteCartSystemTest < ApplicationSystemTestCase
  test "buyer adds a product and the cart re-prices live as the quantity changes" do
    mixer = products(:mixer)
    mixer.price_tiers.create!(min_quantity: 5, unit_price_halalas: 420_000)

    visit_host Hosts.store_host(stores(:elshohail)), "/products/#{mixer.id}?locale=en"
    click_on "Add to Quote"
    assert_selector "[data-toast=success]", text: "Added to your quote request"
    assert_selector "#cart_count [data-count='1']"

    find("#cart_count").click
    assert_selector "#cart_total", text: "10,350.00"

    fill_in "Quantity for Dough Mixer 20L", with: "5"
    assert_selector "#cart_total", text: "24,150.00"
  end
end
