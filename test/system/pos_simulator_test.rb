require "application_system_test_case"

class PosSimulatorTest < ApplicationSystemTestCase
  test "the merchant turns on POS sync and the simulator's stock count updates the product" do
    visit_host Hosts.admin_host, "/session/new?locale=en"
    fill_in "Email", with: users(:elshohail_owner).email_address
    fill_in "Password", with: "password"
    click_on "Sign In", class: "btn-primary"
    assert_selector "h1", text: "Dashboard"

    click_on "Fina POS sync"
    check "Sync with Fina POS"
    click_on "Save"
    assert_selector "#pos_secret"

    within("#pos_simulator") do
      fill_in "SKU or POS code", with: "MX-20"
      fill_in "Quantity", with: "17"
      click_on "Send stock count"
    end
    assert_selector "[data-toast]", text: "MX-20 stock set to 17 from the POS"
    assert_selector "#pos_events", text: "stock.updated"
    assert_equal 17, products(:mixer).reload.stock_qty
  end
end
