require "test_helper"

class Dashboard::KpisTest < ActiveSupport::TestCase
  test "summarizes products, open requests, won value and pending payments" do
    store = stores(:elshohail)
    quote = quote_requests(:nakhla_mixers)
    item = quote_items(:nakhla_mixer)
    Quotes::SendQuoteService.call(quote_request: quote, user: users(:elshohail_owner), params: { items: { item.id.to_s => { quantity: "6", unit_price: "4,200" } } })
    Quotes::TransitionService.call(quote, :accept, actor: "buyer")
    store.quote_requests.create!(customer: customers(:nakhla)) # a new request

    kpis = Dashboard::Kpis.new(store).to_h
    assert_equal [ 2, 1, 1 ], kpis.values_at(:products_total, :products_active, :products_needing_attention)
    assert_equal [ 1, 0 ], kpis.values_at(:requests_needs_reply, :requests_awaiting_buyer)
    assert_equal [ 2_898_000, 1 ], kpis.values_at(:accepted_value_halalas, :accepted_count)
    assert_equal [ 2_898_000, 1 ], kpis.values_at(:pending_payments_halalas, :pending_payments_count)
  end
end
