require "application_system_test_case"

# The demo script end to end: buyer requests, merchant quotes, buyer accepts on WhatsApp, pays, gets the invoice.
class PitchTest < ApplicationSystemTestCase
  include ActiveJob::TestHelper

  test "request → quote → WhatsApp accept → payment → ZATCA invoice" do
    Otp::TestDeliverer.deliveries.clear
    store_host = Hosts.store_host(stores(:elshohail))

    using_session(:buyer) do
      visit_host store_host, "/products/#{products(:mixer).id}?locale=en"
      fill_in "quantity", with: "6"
      click_on "Add to Quote"
      find("#cart_count").click
      click_on "Sign in to send your request"
      fill_in "Mobile number", with: customers(:nakhla).phone
      click_on "Send code"
      assert_selector "h1", text: "Enter your code"
      fill_in "Verification code", with: Otp::TestDeliverer.last_code
      click_on "Sign in", class: "btn-primary"
      click_on "Send request"
      assert_text "Your request was sent"
    end
    reference = QuoteRequest.order(:id).last.reference_code

    using_session(:merchant) do
      visit "/?locale=en"
      click_on "Open demo store"
      assert_selector "#current_user"
      click_on "Quote Requests"
      click_on reference
      perform_enqueued_jobs { click_on "Send Quote"; assert_selector "#quoted_items" }
      click_on "WhatsApp simulator"
      within("#whatsapp_thread") { all("button", text: "Accept").last.click }
      assert_selector "#whatsapp_thread", text: "Quotation #{reference} is accepted"
    end

    using_session(:buyer) do
      visit_host store_host, "/requests/#{reference}"
      click_on "View quotation"
      click_on "Pay now"
      find("input[name=method_type][value=mada]").click
      click_on "Pay"
      click_on "Approve payment"
      assert_selector "[data-toast=success]", text: "Payment received"
      click_on "View tax invoice"
      assert_selector "#zatca_qr svg"
    end
  end
end
