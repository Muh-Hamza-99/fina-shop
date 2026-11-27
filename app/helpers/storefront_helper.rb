module StorefrontHelper
  # Quantity bands for a product's price table, starting at its MOQ and priced the same way quotes are:
  # [{ from: 2, to: 4, unit_price_halalas: 450_000 }, { from: 5, to: 14, ... }, { from: 15, to: nil, ... }]
  def price_tier_ranges(product)
    moq = product.min_order_qty
    starts = [ moq, *product.price_tiers.map(&:min_quantity).select { |quantity| quantity > moq } ]

    starts.each_with_index.map do |from, index|
      { from: from, to: starts[index + 1]&.pred, unit_price_halalas: product.unit_price_halalas_for(from) }
    end
  end
end
