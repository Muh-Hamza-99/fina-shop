require "test_helper"

class Admin::QuoteRequestsControllerTest < ActionDispatch::IntegrationTest
  setup do
    host! Hosts.admin_host
    sign_in_as users(:elshohail_owner)
    @quote = quote_requests(:nakhla_mixers)
  end

  test "opening a new request marks it viewed, then the merchant sends a quote" do
    get admin_quote_request_path(@quote)
    assert_response :success
    assert @quote.reload.viewed?

    item = quote_items(:nakhla_mixer)
    post admin_quote_request_quote_path(@quote), params: { quote: { items: { item.id => { quantity: 6, unit_price: "4,200" } } } }
    assert_redirected_to admin_quote_request_path(@quote)
    assert @quote.reload.quoted?
    assert_equal 2_898_000, @quote.total_halalas
  end

  test "lists requests with filters" do
    get admin_quote_requests_path(filter: "needs_reply")
    assert_select "#quote_requests tbody tr", 1
    get admin_quote_requests_path(filter: "awaiting_buyer")
    assert_select "#quote_requests", count: 0
  end

  test "another store's requests are not reachable" do
    stores(:bare).update!(quote_sequence: 41) # references are per store; avoid matching our own Q-…-000001
    other = stores(:bare).quote_requests.create!(customer: customers(:bare_buyer))
    get admin_quote_request_path(other)
    assert_response :not_found
    post admin_quote_request_quote_path(other), params: { quote: { items: {} } }
    assert_response :not_found
  end
end
