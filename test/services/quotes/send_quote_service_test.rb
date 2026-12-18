require "test_helper"

class Quotes::SendQuoteServiceTest < ActiveSupport::TestCase
  setup do
    @quote = quote_requests(:nakhla_mixers) # 6 × MX-20
    @item = quote_items(:nakhla_mixer)
  end

  def send_quote(preview: false, **params)
    Quotes::SendQuoteService.call(quote_request: @quote, user: users(:elshohail_owner), preview: preview, params: {
      items: { @item.id.to_s => { quantity: "8", unit_price: "4,100" } }, shipping: "500", discount: "1,000",
      valid_until: 7.days.from_now.to_date.to_s, message: "Delivery in 3 days"
    }.merge(params))
  end

  test "prices the merchant's lines, saves them and sends the quote" do
    result = send_quote

    assert result.sent
    @quote.reload
    assert @quote.quoted?
    assert_equal [ 8, 410_000, 3_280_000 ], [ @item.reload.quoted_qty, @item.quoted_unit_price_halalas, @item.line_total_halalas ]
    # 32,800 − 1,000 + 500 shipping = 32,300 taxable; VAT 4,845; total 37,145
    assert_equal [ 3_280_000, 100_000, 50_000, 484_500, 3_714_500 ],
      [ @quote.subtotal_halalas, @quote.discount_halalas, @quote.shipping_halalas, @quote.vat_halalas, @quote.total_halalas ]
    assert_equal "Delivery in 3 days", @quote.merchant_notes
    assert @quote.expires_at.future?
  end

  test "preview prices without saving" do
    result = send_quote(preview: true)
    assert_not result.sent
    assert_equal 3_714_500, result.pricing.total_halalas
    assert @quote.reload.submitted?
  end

  test "reports missing prices and past validity dates" do
    result = send_quote(items: { @item.id.to_s => { quantity: "8", unit_price: "" } }, valid_until: Date.yesterday.to_s)
    assert_equal({ "item_#{@item.id}_unit_price": :price_required, valid_until: :must_be_future }, result.errors)
    assert @quote.reload.submitted?
  end
end
