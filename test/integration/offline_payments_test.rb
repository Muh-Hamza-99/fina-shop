require "test_helper"

class OfflinePaymentsTest < ActionDispatch::IntegrationTest
  setup do
    host! Hosts.store_host(stores(:elshohail))
    @quote = quote_requests(:nakhla_mixers)
    item = quote_items(:nakhla_mixer)
    Quotes::SendQuoteService.call(quote_request: @quote, user: users(:elshohail_owner), params: { items: { item.id.to_s => { quantity: "6", unit_price: "4,200" } } })
    Quotes::TransitionService.call(@quote, :accept, actor: "buyer")
    @order = @quote.reload.order
  end

  test "net terms are only offered to buyers the merchant approved" do
    get storefront_quote_checkout_path(@quote.public_token)
    assert_select "input[name=method_type][value=net_terms]", 0
    post storefront_quote_checkout_path(@quote.public_token), params: { method_type: "net_terms" }
    assert_redirected_to storefront_quote_checkout_path(@quote.public_token)

    @order.customer.update!(net_terms_days: 30)
    post storefront_quote_checkout_path(@quote.public_token), params: { method_type: "net_terms" }
    transaction = @order.payment_transactions.sole
    assert_redirected_to storefront_offline_payment_path(transaction.idempotency_key)
    assert_equal 30.days.from_now.to_date, transaction.due_on
    assert @order.reload.pending_payment? # until the merchant confirms payment
  end
end
