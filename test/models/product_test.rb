require "test_helper"

class ProductTest < ActiveSupport::TestCase
  test "active products need a category, and a price unless it's hidden" do
    product = products(:oven_draft)
    product.status = "active"
    assert_not product.valid?
    assert product.errors.added?(:base_price, :required_to_publish)
    assert product.errors.added?(:category_id, :required_to_publish)

    product.category = categories(:ovens)
    product.show_price = false
    assert product.valid?, "a product with a hidden price can be active without one"

    product.show_price = nil # store default shows prices
    product.base_price = "1,250.50"
    assert product.valid?
    assert_equal 125_050, product.base_price_halalas
  end

  test "rejects prices that aren't valid SAR amounts" do
    product = products(:oven_draft)
    product.base_price = "12.345"
    assert_not product.valid?
    assert product.errors.added?(:base_price, :invalid)
  end

  test "SKU is normalized and unique within a store only" do
    assert_equal "MX-20", stores(:elshohail).products.new(sku: " mx-20 ").sku
    assert_not stores(:elshohail).products.new(sku: "mx-20", name_ar: "منتج").valid?
    assert stores(:bare).products.new(sku: "MX-20", name_ar: "منتج").valid?
  end
end
