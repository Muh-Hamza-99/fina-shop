require "test_helper"

class Wholesale::QuotePricingCalculatorTest < ActiveSupport::TestCase
  setup do
    @mixer = products(:mixer) # base 4,500.00, MOQ 2
    @mixer.price_tiers.create!(min_quantity: 5, unit_price_halalas: 420_000)
    @mixer.price_tiers.create!(min_quantity: 15, unit_price_halalas: 390_000)
    @mixer.reload
    @oven = products(:oven_draft)
    @oven.update!(base_price_halalas: 100_050)
  end

  def calculate(lines, **options)
    Wholesale::QuotePricingCalculator.call(lines: lines, **options)
  end

  test "prices lines from tiers, then discount, shipping and 15% VAT" do
    result = calculate([ { product: @mixer, quantity: 6 }, { product: @oven, quantity: "3" } ],
      discount_halalas: 20_150, shipping_halalas: 50_000)

    assert result.valid?
    assert_equal [ 420_000, 100_050 ], result.lines.map(&:unit_price_halalas)
    assert_equal [ 2_520_000, 300_150 ], result.lines.map(&:line_total_halalas)
    assert_equal 2_820_150, result.subtotal_halalas
    assert_equal 2_850_000, result.taxable_halalas # subtotal - discount + shipping
    assert_equal 427_500, result.vat_halalas
    assert_equal 3_277_500, result.total_halalas
  end

  test "enforces MOQ for buyers but not for merchant quotes, which can override the price" do
    assert_equal [ :below_moq ], calculate([ { product: @mixer, quantity: 1 } ]).lines.first.errors

    merchant = calculate([ { product: @mixer, quantity: 1, unit_price_halalas: 400_000 } ], enforce_moq: false, require_prices: true)
    assert merchant.valid?
    assert_equal 400_000, merchant.total_halalas - merchant.vat_halalas
  end

  test "discount can't exceed the subtotal" do
    result = calculate([ { product: @oven, quantity: 1 } ], discount_halalas: 999_999)
    assert_equal 100_050, result.discount_halalas
    assert_equal 0, result.total_halalas
  end

  test "unpriced lines are allowed for buyer requests but not merchant quotes" do
    @oven.update!(base_price_halalas: nil)

    request = calculate([ { product: @oven, quantity: 1 }, { product: @mixer, quantity: 2 } ])
    assert request.valid?
    assert_not request.fully_priced?
    assert_equal 900_000, request.subtotal_halalas, "only priced lines count"

    assert_equal [ :no_price ], calculate([ { product: @oven, quantity: 1 } ], require_prices: true).lines.first.errors
  end

  test "rejects invalid quantities and negative amounts" do
    assert_equal [ :invalid_quantity ], calculate([ { product: @oven, quantity: 0 } ]).lines.first.errors
    assert_not calculate([]).valid?
    assert_raises(ArgumentError) { calculate([ { product: @oven, quantity: 1 } ], discount_halalas: -1) }
  end
end
