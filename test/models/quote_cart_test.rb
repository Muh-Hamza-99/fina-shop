require "test_helper"

class QuoteCartTest < ActiveSupport::TestCase
  setup do
    @session = {}
    @cart = QuoteCart.new(@session, stores(:elshohail))
    @mixer = products(:mixer)
    @mixer.price_tiers.create!(min_quantity: 5, unit_price_halalas: 420_000)
  end

  test "adds, sets and removes quantities" do
    @cart.add(@mixer, 2)
    @cart.add(@mixer, 4)
    assert_equal({ @mixer.id => 6 }, @cart.items)

    @cart.set(@mixer, 0)
    assert @cart.empty?
  end

  test "prices lines with volume tiers" do
    @cart.set(@mixer, 6)
    assert_equal 420_000, @cart.pricing.lines.sole.unit_price_halalas
  end

  test "drops products that are no longer visible" do
    @cart.set(@mixer, 3)
    @mixer.update!(status: "draft")
    assert_empty @cart.products
  end

  test "carts are kept per store" do
    @cart.set(@mixer, 3)
    assert QuoteCart.new(@session, stores(:bare)).empty?
  end
end
