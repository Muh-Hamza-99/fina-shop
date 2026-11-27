require "test_helper"

class QuoteRequestTest < ActiveSupport::TestCase
  def create_request(store, customer)
    store.quote_requests.create!(customer: customer)
  end

  test "reference codes count up per store and tokens are unique" do
    first = create_request(stores(:elshohail), customers(:nakhla))
    second = create_request(stores(:elshohail), customers(:nakhla))
    other_store = create_request(stores(:bare), customers(:bare_buyer))

    year = Date.current.year
    assert_equal [ "Q-#{year}-000002", "Q-#{year}-000003" ], [ first, second ].map(&:reference_code) # 000001 is a fixture
    assert_equal "Q-#{year}-000001", other_store.reference_code
    assert_equal 32, first.public_token.length
    assert_not_equal first.public_token, second.public_token
  end

  test "the customer must belong to the same store" do
    request = stores(:elshohail).quote_requests.new(customer: customers(:bare_buyer))
    assert_not request.valid?
    assert request.errors.added?(:customer, :invalid)
  end

  test "item snapshots survive the product being edited or deleted" do
    item = quote_items(:nakhla_mixer)
    products(:mixer).update!(name_en: "Renamed Mixer", sku: "NEW-1")
    assert_equal [ "MX-20", "Dough Mixer 20L" ], [ item.reload.sku_snapshot, item.name(:en) ]

    products(:mixer).destroy!
    assert_nil item.reload.product_id
    assert_equal "Dough Mixer 20L", item.name(:en)
  end
end
