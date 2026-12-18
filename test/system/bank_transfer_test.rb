require "application_system_test_case"

class BankTransferTest < ApplicationSystemTestCase
  setup do
    @store = stores(:elshohail)
    @store.update!(accept_bank_transfer: true, bank_name: "Al Rajhi Bank", bank_account_name: "Elshohail Trading", iban: "SA03 8000 0000 6080 1016 7519")
    @quote = quote_requests(:nakhla_mixers)
    item = quote_items(:nakhla_mixer)
    Quotes::SendQuoteService.call(quote_request: @quote, user: users(:elshohail_owner), params: { items: { item.id.to_s => { quantity: "6", unit_price: "4,200" } } })
    Quotes::TransitionService.call(@quote, :accept, actor: "buyer")
    @order = @quote.reload.order
  end

  test "the buyer transfers and uploads the receipt, the merchant confirms" do
    visit_host Hosts.store_host(@store), "/quotes/#{@quote.public_token}/checkout?locale=en"
    choose "Bank Transfer"
    click_on "Pay"
    assert_selector "#iban", text: "SA03 8000 0000 6080 1016 7519"
    attach_file "Upload your transfer receipt", file_fixture("product.png")
    click_on "Send receipt"
    assert_selector "#receipt_status", text: "Receipt received"

    visit_host Hosts.admin_host, "/session/new?locale=en"
    fill_in "Email", with: users(:elshohail_owner).email_address
    fill_in "Password", with: "password"
    click_on "Sign In", class: "btn-primary"
    assert_selector "h1", text: "Dashboard"
    visit_host Hosts.admin_host, "/quote_requests/#{@quote.to_param}?locale=en"
    assert_link "View transfer receipt"
    accept_confirm { click_on "Confirm payment received" }
    assert_selector "[data-toast]", text: "Payment confirmed"
    assert @order.reload.paid?
  end
end
