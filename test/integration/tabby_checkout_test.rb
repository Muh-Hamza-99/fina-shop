require "test_helper"

class TabbyCheckoutTest < ActionDispatch::IntegrationTest
  API = "https://api.tabby.ai/api/v2"
  SETTINGS = { "TABBY_SECRET_KEY" => "sk_tabby", "TABBY_MERCHANT_CODE" => "elshohail" }.freeze

  setup do
    @store = stores(:elshohail)
    @quote = quote_requests(:nakhla_mixers)
    item = quote_items(:nakhla_mixer)
    Quotes::SendQuoteService.call(quote_request: @quote, user: users(:elshohail_owner), params: { items: { item.id.to_s => { quantity: "6", unit_price: "4,200" } } })
    Quotes::TransitionService.call(@quote, :accept, actor: "buyer")
    @order = @quote.reload.order
    stub_request(:post, "#{API}/checkout").to_return(status: 200, body: {
      id: "sess_1", status: "created", payment: { id: "tp_1" },
      configuration: { available_products: { installments: [ { web_url: "https://checkout.tabby.ai/sess_1" } ] } } }.to_json)
    stub_request(:get, "#{API}/payments/tp_1").to_return(status: 200,
      body: { id: "tp_1", status: "AUTHORIZED", amount: format("%.2f", @order.total_halalas / 100r), currency: "SAR" }.to_json)
  end

  test "Tabby authorizes at checkout and is captured when the merchant fulfills the order" do
    stub_request(:post, "#{API}/payments/tp_1/captures").to_return(status: 200, body: { status: "CLOSED" }.to_json)

    host! Hosts.admin_host
    sign_in_as users(:elshohail_owner) # cookies follow the host they were set on

    with_env(SETTINGS) do
      pay_with_tabby
      assert @order.reload.paid?

      host! Hosts.admin_host
      post admin_order_fulfill_path(@order)
      assert_redirected_to admin_quote_request_path(@quote)
    end

    assert_requested(:post, "#{API}/payments/tp_1/captures") { |request| JSON.parse(request.body)["amount"] == format("%.2f", @order.total_halalas / 100r) }
    assert @order.reload.fulfilled?
  end

  test "canceling an uncaptured Tabby order releases the authorization and restocks" do
    stub_request(:post, "#{API}/payments/tp_1/close").to_return(status: 200, body: "{}")
    with_env(SETTINGS) { pay_with_tabby }
    stock_after_payment = products(:mixer).reload.stock_qty

    with_env(SETTINGS) { Orders::CancelService.call(@order.reload) }

    assert_requested :post, "#{API}/payments/tp_1/close"
    assert @order.reload.canceled?
    assert @order.payment_transactions.sole.refunded?
    assert_equal stock_after_payment + 6, products(:mixer).reload.stock_qty
  end

  private
    def pay_with_tabby
      host! Hosts.store_host(@store)
      post storefront_quote_checkout_path(@quote.public_token), params: { method_type: "tabby" }
      assert_redirected_to "https://checkout.tabby.ai/sess_1"
      get storefront_payment_return_path(@order.payment_transactions.sole.idempotency_key)
      assert_redirected_to storefront_quote_path(@quote.public_token)
    end
end
