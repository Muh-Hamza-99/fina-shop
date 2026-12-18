require "test_helper"

class OrderTest < ActiveSupport::TestCase
  setup do
    @quote = quote_requests(:nakhla_mixers)
    item = quote_items(:nakhla_mixer)
    Quotes::SendQuoteService.call(quote_request: @quote, user: users(:elshohail_owner), params: {
      items: { item.id.to_s => { quantity: "6", unit_price: "4,200" } }, shipping: "500"
    })
  end

  test "accepting a quote creates a pending order with the quoted lines and totals" do
    Quotes::TransitionService.call(@quote, :accept, actor: "buyer")
    order = @quote.reload.order

    assert order.pending_payment?
    assert_match(/\AO-\d{4}-000001\z/, order.number)
    assert_equal @quote.total_halalas, order.total_halalas
    assert_equal [ [ "MX-20", 6, 420_000, 2_520_000 ] ], order.items.pluck(:sku_snapshot, :quantity, :unit_price_halalas, :line_total_halalas)
  end

  test "a quote can only be accepted once, so it gets one order" do
    Quotes::TransitionService.call(@quote, :accept, actor: "buyer")
    assert_raises(Quotes::InvalidTransition) { Quotes::TransitionService.call(@quote, :accept, actor: "buyer") }
    assert_equal 1, Order.where(quote_request: @quote).count
  end
end
