require "application_system_test_case"

class BuyerQuoteRequestTest < ApplicationSystemTestCase
  test "buyer adds a product, signs in with a code and sends a quote request" do
    Otp::TestDeliverer.deliveries.clear
    host = Hosts.store_host(stores(:elshohail))

    visit_host host, "/products/#{products(:mixer).id}?locale=en"
    click_on "Add to Quote"
    assert_selector "#cart_count [data-count='1']"

    find("#cart_count").click
    click_on "Sign in to send your request"
    fill_in "Mobile number", with: "0559998888"
    click_on "Send code"
    assert_selector "h1", text: "Enter your code" # the code exists once the request has finished
    fill_in "Verification code", with: Otp::TestDeliverer.last_code
    click_on "Sign in", class: "btn-primary"

    fill_in "Notes for the store (optional)", with: "Deliver to Dammam"
    click_on "Send request"

    assert_selector "[data-toast=success]", text: "Your quote request was sent."
    assert_selector "h1", text: /Q-\d{4}-\d{6}/
    assert_text "Your request was sent"
    assert_selector "#cart_count [data-count='0']"
  end
end
