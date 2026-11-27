# Prices a quote: per-line unit prices (merchant override, else volume tier, else base price),
# then subtotal, discount, shipping and 15% VAT. All amounts are integer halalas.
#
#   result = Wholesale::QuotePricingCalculator.call(
#     lines: [ { product: mixer, quantity: 6 }, { product: oven, quantity: 2, unit_price_halalas: 95_000 } ],
#     discount_halalas: 10_000, shipping_halalas: 50_000
#   )
#   result.valid?          # => true unless a line has an error
#   result.total_halalas   # => subtotal - discount + shipping + VAT
#
# Buyer requests use the defaults: MOQ is enforced and unpriced lines (hidden prices) are allowed.
# Merchant quotes pass enforce_moq: false (negotiation can go below MOQ) and require_prices: true.
module Wholesale
  class QuotePricingCalculator
    Line = Data.define(:product, :quantity, :unit_price_halalas, :line_total_halalas, :errors) do
      def priced? = !unit_price_halalas.nil?
      def valid? = errors.empty?
    end

    Result = Data.define(:lines, :subtotal_halalas, :discount_halalas, :shipping_halalas, :taxable_halalas, :vat_halalas, :total_halalas) do
      def valid? = lines.any? && lines.all?(&:valid?)
      def fully_priced? = lines.all?(&:priced?)
    end

    def self.call(...) = new(...).call

    def initialize(lines:, discount_halalas: 0, shipping_halalas: 0, enforce_moq: true, require_prices: false)
      @lines = lines
      @discount_halalas = non_negative!(discount_halalas, :discount_halalas)
      @shipping_halalas = non_negative!(shipping_halalas, :shipping_halalas)
      @enforce_moq = enforce_moq
      @require_prices = require_prices
    end

    def call
      lines = @lines.map { |line| price_line(**line) }
      subtotal = lines.sum { |line| line.line_total_halalas.to_i }
      discount = [ @discount_halalas, subtotal ].min
      taxable = subtotal - discount + @shipping_halalas
      vat = Vat.amount(taxable)

      Result.new(lines: lines, subtotal_halalas: subtotal, discount_halalas: discount, shipping_halalas: @shipping_halalas,
        taxable_halalas: taxable, vat_halalas: vat, total_halalas: taxable + vat)
    end

    private
      def price_line(product:, quantity:, unit_price_halalas: nil)
        errors = []
        quantity = Integer(quantity, exception: false)

        if quantity.nil? || quantity < 1
          errors << :invalid_quantity
          quantity = nil
        elsif @enforce_moq && quantity < product.min_order_qty
          errors << :below_moq
        end

        unit_price = unit_price_halalas.nil? ? (quantity && product.unit_price_halalas_for(quantity)) : non_negative!(unit_price_halalas, :unit_price_halalas)
        errors << :no_price if unit_price.nil? && @require_prices && quantity

        Line.new(product: product, quantity: quantity, unit_price_halalas: unit_price,
          line_total_halalas: (unit_price * quantity if unit_price && quantity), errors: errors)
      end

      def non_negative!(amount, name)
        raise ArgumentError, "#{name} must be a non-negative Integer" unless amount.is_a?(Integer) && amount >= 0
        amount
      end
  end
end
