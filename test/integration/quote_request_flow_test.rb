require "test_helper"

class QuoteRequestFlowTest < ActionDispatch::IntegrationTest
  setup { host! Hosts.store_host(stores(:elshohail)) }

  test "a signed-in buyer sends their cart and sees the request" do
    sign_in_customer customers(:nakhla)
    post storefront_cart_items_path, params: { product_id: products(:mixer).id, quantity: 3 }

    assert_difference -> { QuoteRequest.count } do
      post storefront_quote_requests_path, params: { buyer_notes: "Before Thursday" }
    end
    request = QuoteRequest.last
    assert_redirected_to storefront_quote_request_path(request)
    assert_equal customers(:nakhla), request.customer

    get storefront_quote_requests_path
    assert_select "#quote_requests a[href=?]", storefront_quote_request_path(request)
  end

  test "signed-out buyers must sign in to send" do
    post storefront_quote_requests_path
    assert_response :redirect
    assert_match %r{/session/new}, response.location
  end

  test "buyers only see their own requests" do
    other_buyer = stores(:elshohail).customers.create!(phone: "0557776666")
    sign_in_customer other_buyer

    get storefront_quote_request_path(quote_requests(:nakhla_mixers))
    assert_response :not_found
  end
end
