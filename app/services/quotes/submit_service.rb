# Turns a buyer's quote cart into a submitted QuoteRequest with item snapshots.
#
#   result = Quotes::SubmitService.call(store:, customer:, cart:, buyer_notes: "Deliver to Dammam")
#   result.quote_request  # when result.success?
#   result.error          # :empty | :invalid_lines (below MOQ or bad quantity)
module Quotes
  class SubmitService
    Result = Data.define(:quote_request, :error) do
      def success? = error.nil?
    end

    def self.call(...) = new(...).call

    def initialize(store:, customer:, cart:, buyer_notes: nil)
      @store, @customer, @cart, @buyer_notes = store, customer, cart, buyer_notes
    end

    def call
      pricing = @cart.pricing
      return Result.new(quote_request: nil, error: :empty) if pricing.lines.empty?
      return Result.new(quote_request: nil, error: :invalid_lines) unless pricing.valid?

      quote_request = QuoteRequest.transaction do
        request = @store.quote_requests.create!(customer: @customer, buyer_notes: @buyer_notes.presence, **estimate(pricing))
        pricing.lines.each_with_index do |line, position|
          # Hidden prices stay unrecorded: the buyer never saw them, so they didn't request them.
          requested_price = line.product.price_shown? ? line.unit_price_halalas : nil
          request.items << QuoteItem.snapshot(line.product, requested_qty: line.quantity, requested_unit_price_halalas: requested_price, position: position)
        end
        request.events.create!(actor_type: "buyer", action: "submitted", note: @buyer_notes.presence)
        request
      end

      @cart.clear
      Broadcaster.changed(quote_request)
      Result.new(quote_request: quote_request, error: nil)
    end

    private
      # The buyer's estimate, only when every price was visible to them.
      def estimate(pricing)
        return {} unless pricing.lines.all? { |line| line.product.price_shown? && line.priced? }

        { subtotal_halalas: pricing.subtotal_halalas, vat_halalas: pricing.vat_halalas, total_halalas: pricing.total_halalas }
      end
  end
end
