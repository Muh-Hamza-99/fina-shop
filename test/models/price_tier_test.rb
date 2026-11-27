require "test_helper"

class PriceTierTest < ActiveSupport::TestCase
  setup do
    @product = products(:mixer) # base price 4,500.00
    @product.price_tiers.create!(min_quantity: 5, unit_price_halalas: 420_000)
    @product.price_tiers.create!(min_quantity: 15, unit_price_halalas: 390_000)
    @product.reload
  end

  test "unit price is the highest tier reached, else the base price" do
    assert_equal 450_000, @product.unit_price_halalas_for(3)
    assert_equal 420_000, @product.unit_price_halalas_for(5)
    assert_equal 420_000, @product.unit_price_halalas_for(14)
    assert_equal 390_000, @product.unit_price_halalas_for(100)
    assert_equal 450_000, products(:oven_draft).tap { |p| p.base_price_halalas = 450_000 }.unit_price_halalas_for(50), "no tiers"
  end

  test "tiers must get cheaper as quantity grows, below the base price" do
    @product.price_tiers_attributes = [ { min_quantity: 30, unit_price: "4,600" } ]
    assert_not @product.valid?
    assert @product.errors.added?(:price_tiers, :must_decrease)
  end

  test "tiers need distinct quantities and a base price" do
    @product.price_tiers_attributes = [ { min_quantity: 5, unit_price: "4,000" } ]
    assert_not @product.valid?
    assert @product.errors.added?(:price_tiers, :duplicate_quantity)

    draft = products(:oven_draft)
    draft.price_tiers_attributes = [ { min_quantity: 5, unit_price: "100" } ]
    assert_not draft.valid?
    assert draft.errors.added?(:price_tiers, :requires_base_price)
  end
end
