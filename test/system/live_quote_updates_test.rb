require "application_system_test_case"

class LiveQuoteUpdatesTest < ApplicationSystemTestCase
  test "the merchant's inbox updates live when the buyer accepts" do
    quote = quote_requests(:nakhla_mixers)
    item = quote_items(:nakhla_mixer)
    Quotes::SendQuoteService.call(quote_request: quote, user: users(:elshohail_owner), params: {
      items: { item.id.to_s => { quantity: "6", unit_price: "4,200" } }
    })

    using_session(:merchant) do
      visit_host Hosts.admin_host, "/session/new?locale=en"
      fill_in "Email", with: users(:elshohail_owner).email_address
      fill_in "Password", with: "password"
      click_on "Sign In", class: "btn-primary"
      assert_selector "#current_user"
      visit_host Hosts.admin_host, "/quote_requests"
      assert_selector "##{dom_id(quote)}", text: "Quotation Sent"
    end

    using_session(:buyer) do
      visit_host Hosts.store_host(stores(:elshohail)), "/quotes/#{quote.public_token}?locale=en"
      accept_confirm { click_on "Accept quotation" }
      assert_selector "#order_summary"
    end

    using_session(:merchant) do
      assert_selector "##{dom_id(quote)}", text: "Accepted" # no reload
    end
  end
end
