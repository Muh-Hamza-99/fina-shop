# The merchant's reply to a quote request: per-line quantities and prices, shipping, discount,
# validity and a message. Prices with the shared calculator (merchant mode), then either returns
# a preview or saves the lines and moves the request to `quoted`.
#
#   Quotes::SendQuoteService.call(quote_request:, user:, preview: false, params: {
#     items: { "12" => { quantity: "6", unit_price: "4,200" } },
#     shipping: "500", discount: "", valid_until: "2026-12-31", message: "Delivery in 3 days"
#   })
module Quotes
  class SendQuoteService
    EDITABLE_STATUSES = %w[submitted viewed revised].freeze

    Result = Data.define(:pricing, :errors, :sent) do
      def success? = errors.empty?
    end

    def self.call(...) = new(...).call

    def initialize(quote_request:, user:, params:, preview: false)
      @quote_request, @user, @params, @preview = quote_request, user, params, preview
      @errors = {}
    end

    def call
      return failure(:base, :not_editable) unless @quote_request.status.in?(EDITABLE_STATUSES)

      lines = parse_lines
      shipping = parse_amount(:shipping)
      discount = parse_amount(:discount)
      expires_at = parse_validity
      return Result.new(pricing: nil, errors: @errors, sent: false) if @errors.any?

      pricing = Wholesale::QuotePricingCalculator.call(lines: lines.map { |line| line.except(:item) },
        discount_halalas: discount, shipping_halalas: shipping, enforce_moq: false, require_prices: true)
      return Result.new(pricing: pricing, errors: {}, sent: false) if @preview

      save(lines, pricing, expires_at)
      Result.new(pricing: pricing, errors: {}, sent: true)
    end

    private
      def parse_lines
        @quote_request.items.map do |item|
          values = @params.dig(:items, item.id.to_s) || {}
          quantity = Integer(values[:quantity].to_s, exception: false)
          @errors[:"item_#{item.id}_quantity"] = :invalid_quantity unless quantity&.positive?
          price = parse_sar(values[:unit_price], :"item_#{item.id}_unit_price", required: true)
          # The product may have been deleted since; merchant mode only needs the override price.
          { item: item, product: item.product, quantity: quantity, unit_price_halalas: price }
        end
      end

      def parse_amount(field) = parse_sar(@params[field], field, required: false) || 0

      def parse_sar(value, field, required:)
        if value.blank?
          @errors[field] = :price_required if required
          return nil
        end

        Halalas.from_sar(value)
      rescue ArgumentError
        @errors[field] = :invalid_amount
        nil
      end

      def parse_validity
        return nil if @params[:valid_until].blank?

        date = Date.parse(@params[:valid_until].to_s)
        return date.end_of_day if date > Date.current

        @errors[:valid_until] = :must_be_future
        nil
      rescue Date::Error
        @errors[:valid_until] = :invalid_date
        nil
      end

      def save(lines, pricing, expires_at)
        QuoteRequest.transaction do
          lines.zip(pricing.lines).each do |line, priced|
            line[:item].update!(quoted_qty: priced.quantity, quoted_unit_price_halalas: priced.unit_price_halalas,
              line_total_halalas: priced.line_total_halalas)
          end
          TransitionService.call(@quote_request, :quote, actor: "merchant", user: @user, note: @params[:message],
            attributes: { subtotal_halalas: pricing.subtotal_halalas, discount_halalas: pricing.discount_halalas,
                          shipping_halalas: pricing.shipping_halalas, vat_halalas: pricing.vat_halalas,
                          total_halalas: pricing.total_halalas, expires_at: expires_at, merchant_notes: @params[:message].presence })
        end
      end

      def failure(field, error) = Result.new(pricing: nil, errors: { field => error }, sent: false)
  end
end
