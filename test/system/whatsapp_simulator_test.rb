require "application_system_test_case"

class WhatsappSimulatorTest < ApplicationSystemTestCase
  include ActiveJob::TestHelper

  test "the merchant sends a quote and accepts it as the buyer from the WhatsApp simulator" do
    quote = quote_requests(:nakhla_mixers)
    visit_host Hosts.admin_host, "/session/new?locale=en"
    fill_in "Email", with: users(:elshohail_owner).email_address
    fill_in "Password", with: "password"
    click_on "Sign In", class: "btn-primary"
    assert_selector "#current_user"

    visit_host Hosts.admin_host, "/quote_requests/#{quote.reference_code}"
    perform_enqueued_jobs { click_on "Send Quote"; assert_selector "#quoted_items" }

    click_on "WhatsApp simulator"
    within("#whatsapp_thread") { click_on "Accept" }
    assert_selector "#whatsapp_thread", text: "Quotation #{quote.reference_code} is accepted"
    assert quote.reload.accepted?
  end
end
