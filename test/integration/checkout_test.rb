require "test_helper"

class CheckoutTest < ActionDispatch::IntegrationTest
  setup do
    host! Hosts.store_host(stores(:elshohail))
    @quote = quote_requests(:nakhla_mixers)
    item = quote_items(:nakhla_mixer)
    Quotes::SendQuoteService.call(quote_request: @quote, user: users(:elshohail_owner), params: { items: { item.id.to_s => { quantity: "6", unit_price: "4,200" } } })
    Quotes::TransitionService.call(@quote, :accept, actor: "buyer")
    @order = @quote.reload.order
  end

  test "the buyer pays with a simulated mada card" do
    get storefront_quote_checkout_path(@quote.public_token)
    assert_select "input[name=method_type][value=fina_pay][checked]"

    post storefront_quote_checkout_path(@quote.public_token), params: { method_type: "mada" }
    transaction = @order.payment_transactions.sole
    assert_redirected_to storefront_demo_payment_path(transaction.external_id)

    patch storefront_demo_payment_path(transaction.external_id), params: { outcome: "approve" }
    assert_redirected_to storefront_quote_path(@quote.public_token)
    assert @order.reload.paid?
  end

  test "a declined payment sends the buyer back to retry" do
    post storefront_quote_checkout_path(@quote.public_token), params: { method_type: "tabby" }
    first = @order.payment_transactions.sole
    patch storefront_demo_payment_path(first.external_id), params: { outcome: "decline" }
    assert_redirected_to storefront_quote_checkout_path(@quote.public_token)

    post storefront_quote_checkout_path(@quote.public_token), params: { method_type: "fina_pay" }
    second = @order.payment_transactions.order(:id).last
    patch storefront_demo_payment_path(second.external_id), params: { outcome: "approve" }
    assert @order.reload.paid?
    assert first.reload.failed?
  end

  test "paid orders can't be paid again" do
    @order.update!(status: "paid")
    get storefront_quote_checkout_path(@quote.public_token)
    assert_redirected_to storefront_quote_path(@quote.public_token)
  end
end
