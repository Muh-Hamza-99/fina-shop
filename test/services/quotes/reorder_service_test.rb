require "test_helper"

class Quotes::ReorderServiceTest < ActiveSupport::TestCase
  setup do
    @quote_request = quote_requests(:nakhla_mixers)
    @cart = QuoteCart.new({}, stores(:elshohail))
  end

  test "puts the quoted quantities back in the cart and skips products no longer on sale" do
    quote_items(:nakhla_mixer).update!(quoted_qty: 8)
    @quote_request.items.create!(product: products(:oven_draft), sku_snapshot: "OV-1", name_ar_snapshot: "فرن", name_en_snapshot: "Oven",
      requested_qty: 1, position: 1)
    @quote_request.update_columns(status: "converted_to_order")

    result = Quotes::ReorderService.call(quote_request: @quote_request.reload, cart: @cart)

    assert_equal({ products(:mixer).id => 8 }, @cart.items)
    assert_equal [ 1, [ "فرن" ] ], [ result.added, result.skipped ]
    assert @cart.pricing.valid?
  end

  test "only accepted quotes and paid orders can be reordered" do
    assert_raises(ArgumentError) { Quotes::ReorderService.call(quote_request: @quote_request, cart: @cart) }
  end
end
