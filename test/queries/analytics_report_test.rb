require "test_helper"

class Analytics::ReportTest < ActiveSupport::TestCase
  test "computes the funnel, conversion rates, average value and median response time" do
    store = stores(:elshohail)
    2.times { |i| store.page_visits.create!(path: "/", visitor_hash: "v#{i}", visited_on: Date.current, product: products(:mixer)) }

    quote = quote_requests(:nakhla_mixers)
    quote.update_columns(created_at: 3.hours.ago)
    item = quote_items(:nakhla_mixer)
    Quotes::SendQuoteService.call(quote_request: quote, user: users(:elshohail_owner), params: { items: { item.id.to_s => { quantity: "6", unit_price: "4,200" } } })
    Quotes::TransitionService.call(quote, :accept, actor: "buyer")
    store.quote_requests.create!(customer: customers(:nakhla)) # unanswered

    report = Analytics::Report.new(store, days: "7").to_h
    assert_equal 7, report[:days]
    assert_equal({ page_views: 2, visitors: 2, product_views: 2, requests: 2, quoted: 1, accepted: 1, paid: 0 }, report[:funnel].to_h)
    assert_equal [ 100.0, 0.0 ], report.values_at(:quote_to_accept, :quote_to_paid)
    assert_equal 2_898_000, report[:average_quote_halalas]
    assert_in_delta 3.0, report[:median_response_hours], 0.1
    assert_equal [ [ products(:mixer), 2 ] ], report[:top_products]
    assert_equal [ [ categories(:mixers), 1 ] ], report[:top_categories]
  end
end
