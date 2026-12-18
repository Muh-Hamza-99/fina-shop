require "test_helper"

class FinaPayCheckoutTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper

  API = "https://api.pay.fina.sa/v1/payment_links"
  SETTINGS = { "FINA_PAY_SECRET_KEY" => "sk_fina", "FINA_PAY_WEBHOOK_SECRET" => "fina-hook" }.freeze

  setup do
    host! Hosts.store_host(stores(:elshohail))
    @quote = quote_requests(:nakhla_mixers)
    item = quote_items(:nakhla_mixer)
    Quotes::SendQuoteService.call(quote_request: @quote, user: users(:elshohail_owner), params: { items: { item.id.to_s => { quantity: "6", unit_price: "4,200" } } })
    Quotes::TransitionService.call(@quote, :accept, actor: "buyer")
    @order = @quote.reload.order
  end

  test "Fina Pay checkout settles from a signed webhook" do
    stub_request(:post, API).to_return(status: 201, body: { id: "pl_1", checkout_url: "https://checkout.pay.fina.sa/pl_1", status: "pending" }.to_json)
    stub_request(:get, "#{API}/pl_1").to_return(status: 200, body: { id: "pl_1", status: "paid", amount_halalas: @order.total_halalas, currency: "SAR" }.to_json)
    body = { id: "evt_9", type: "payment_link.paid", data: { payment_link_id: "pl_1" } }.to_json

    with_env(SETTINGS) do
      post storefront_quote_checkout_path(@quote.public_token), params: { method_type: "fina_pay" }
      assert_redirected_to "https://checkout.pay.fina.sa/pl_1"

      post payments_webhook_path("fina_pay"), params: body, headers: { "Content-Type" => "application/json", "X-Fina-Signature" => "sha256=bad" }
      assert_response :unauthorized

      perform_enqueued_jobs do
        post payments_webhook_path("fina_pay"), params: body,
          headers: { "Content-Type" => "application/json", "X-Fina-Signature" => "sha256=#{OpenSSL::HMAC.hexdigest("SHA256", "fina-hook", body)}" }
      end
    end

    assert_response :ok
    assert @order.reload.paid?
  end
end
