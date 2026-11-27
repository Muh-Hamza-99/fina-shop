require "test_helper"

class Quotes::SubmitServiceTest < ActiveSupport::TestCase
  setup do
    @store, @customer = stores(:elshohail), customers(:nakhla)
    @cart = QuoteCart.new({}, @store)
    @mixer = products(:mixer) # 4,500.00, MOQ 2
    @mixer.price_tiers.create!(min_quantity: 5, unit_price_halalas: 420_000)
  end

  def submit(notes: "Deliver to Dammam")
    Quotes::SubmitService.call(store: @store, customer: @customer, cart: @cart, buyer_notes: notes)
  end

  test "creates the request with item snapshots, an event and the estimate, then clears the cart" do
    @cart.set(@mixer, 6)
    result = submit

    request = result.quote_request
    assert result.success?
    assert request.submitted?
    assert_equal "Deliver to Dammam", request.buyer_notes
    item = request.items.sole
    assert_equal [ "MX-20", 6, 420_000 ], [ item.sku_snapshot, item.requested_qty, item.requested_unit_price_halalas ]
    assert_equal 2_898_000, request.total_halalas # 6 × 4,200 + VAT
    assert_equal [ [ "buyer", "submitted" ] ], request.events.pluck(:actor_type, :action)
    assert @cart.empty?

    @mixer.update!(base_price_halalas: 999_900)
    assert_equal 420_000, item.reload.requested_unit_price_halalas, "snapshots don't follow later price changes"
  end

  test "hidden prices aren't recorded and no estimate is kept" do
    @mixer.update!(show_price: false)
    @cart.set(@mixer, 6)
    request = submit.quote_request

    assert_nil request.items.sole.requested_unit_price_halalas
    assert_equal 0, request.total_halalas
  end

  test "refuses empty carts and quantities below the MOQ" do
    assert_equal :empty, submit.error

    @cart.set(@mixer, 1)
    assert_no_difference -> { QuoteRequest.count } do
      assert_equal :invalid_lines, submit.error
    end
    assert_not @cart.empty?
  end
end
