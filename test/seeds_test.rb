require "test_helper"
require Rails.root.join("db/seeds/demo")

class SeedsTest < ActiveSupport::TestCase
  test "the demo seed builds every quote state and is idempotent" do
    store = Seeds::Demo.run(subdomain: "seed-check") # a fresh store; "elshohail" is a fixture
    assert_equal QuoteRequest::STATUSES.sort, store.quote_requests.distinct.pluck(:status).sort
    assert store.orders.paid.exists?

    assert_no_difference %w[Store.count Product.count Customer.count QuoteRequest.count Order.count] do
      Seeds::Demo.run(subdomain: "seed-check")
    end
  end
end
