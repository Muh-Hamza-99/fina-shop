# Puts an accepted quote's or paid order's products back in the buyer's quote cart. The cart prices
# them at today's tiers; products no longer on sale are skipped and reported.
#
#   result = Quotes::ReorderService.call(quote_request:, cart:)
#   result.added    # number of products put in the cart
#   result.skipped  # names of products that are no longer available
module Quotes
  class ReorderService
    REORDERABLE = %w[accepted converted_to_order].freeze

    Result = Data.define(:added, :skipped)

    def self.call(...) = new(...).call

    def initialize(quote_request:, cart:)
      @quote_request, @cart = quote_request, cart
    end

    def call
      raise ArgumentError, "quote #{@quote_request.reference_code} can't be reordered" unless @quote_request.status.in?(REORDERABLE)

      available = @quote_request.store.products.visible.where(id: @quote_request.items.map(&:product_id)).index_by(&:id)
      added, skipped = @quote_request.items.partition { |item| available.key?(item.product_id) }
      added.each do |item|
        product = available[item.product_id]
        @cart.set(product, [ item.quoted_qty || item.requested_qty, product.min_order_qty ].max)
      end
      Result.new(added: added.size, skipped: skipped.map(&:name))
    end
  end
end
