require "test_helper"

class Payments::SettleOrderServiceTest < ActiveSupport::TestCase
  setup do
    quote = quote_requests(:nakhla_mixers)
    item = quote_items(:nakhla_mixer)
    Quotes::SendQuoteService.call(quote_request: quote, user: users(:elshohail_owner), params: { items: { item.id.to_s => { quantity: "6", unit_price: "4,200" } } })
    Quotes::TransitionService.call(quote, :accept, actor: "buyer")
    @order = quote.reload.order
    Inventory::AdjustService.call(product: products(:mixer), set_to: 10, reason: "manual_count")
    @transaction = @order.payment_transactions.create!(store: @order.store, provider: "demo", method_type: "mada", amount_halalas: @order.total_halalas)
  end

  def settle(status: "paid", amount: @order.total_halalas, currency: "SAR")
    Payments::SettleOrderService.call(@transaction, verdict: { status: status, amount_halalas: amount, currency: currency, raw: { id: "x" } })
  end

  test "a matching payment marks the order paid, takes stock and converts the quote" do
    assert settle.paid?

    assert @order.reload.paid?
    assert @transaction.reload.paid?
    assert_equal 4, products(:mixer).reload.stock_qty
    assert @order.quote_request.reload.converted_to_order?
  end

  test "settling twice changes nothing" do
    settle
    assert_no_difference -> { StockAdjustment.count } do
      assert settle.paid?
    end
  end

  test "rejects a payment whose amount or currency doesn't match" do
    result = settle(amount: @order.total_halalas - 1)
    assert_equal :amount_mismatch, result.error
    assert @order.reload.pending_payment?
    assert @transaction.reload.failed?
  end

  test "a declined payment leaves the order unpaid so the buyer can retry" do
    assert_equal "failed", settle(status: "failed").status
    assert @order.reload.pending_payment?
  end
end
