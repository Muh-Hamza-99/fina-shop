module Catalog
  # Drafts bilingual product descriptions and volume price tiers for the product form with Claude.
  # Tiers are checked before they're offered: above the MOQ, below the base price, cheaper as quantity grows.
  class CopySuggester
    Suggestion = Data.define(:description_ar, :description_en, :tiers, :tier_note)

    SCHEMA = {
      type: "object",
      additionalProperties: false,
      required: %w[description_ar description_en tiers tier_note],
      properties: {
        description_ar: { type: "string" },
        description_en: { type: "string" },
        tiers: {
          type: "array",
          items: {
            type: "object", additionalProperties: false, required: %w[min_quantity unit_price],
            properties: { min_quantity: { type: "integer" }, unit_price: { type: "number" } }
          }
        },
        tier_note: { type: "string" }
      }
    }.freeze

    SYSTEM = <<~PROMPT.freeze
      You write product copy and volume pricing for a Saudi wholesale (B2B) store. Buyers are shop owners,
      restaurants and companies ordering in bulk.

      - description_ar: 2-3 sentences of natural Modern Standard Arabic (not a translation) on what the product is,
        who it's for and the practical details given. No prices, no claims the input doesn't support, no emoji.
      - description_en: the same content in plain English.
      - tiers: 2 or 3 volume price breaks in Saudi riyals per unit, only if a base price is given (otherwise an empty list).
        Each min_quantity must be above the minimum order quantity, and prices must drop as quantity grows, staying
        within a typical wholesale discount (about 3-12% off the base price at the largest tier). Round prices sensibly.
      - tier_note: one short sentence in the merchant's language (Arabic unless the product only has an English name)
        explaining the tiers, or an empty string.
    PROMPT

    def self.call(**product) = new.call(**product)

    def call(name_ar:, name_en:, sku:, category:, base_price_halalas:, min_order_qty:, description: nil)
      result = Ai.client.json(system: SYSTEM, effort: "low", schema: SCHEMA, prompt: <<~PROMPT)
        Product name (Arabic): #{name_ar.presence || "-"}
        Product name (English): #{name_en.presence || "-"}
        SKU: #{sku.presence || "-"}
        Category: #{category.presence || "-"}
        Base price (SAR): #{base_price_halalas ? sar(base_price_halalas) : "not set"}
        Minimum order quantity: #{min_order_qty}
        Merchant's notes or current description: #{description.presence || "-"}
      PROMPT

      Suggestion.new(description_ar: result["description_ar"].to_s.strip, description_en: result["description_en"].to_s.strip,
        tiers: valid_tiers(result["tiers"], base_price_halalas, min_order_qty), tier_note: result["tier_note"].to_s.strip)
    end

    private
      def sar(halalas) = format("%.2f", halalas / 100r)

      def valid_tiers(tiers, base_price_halalas, min_order_qty)
        return [] unless base_price_halalas

        last_quantity, last_price = min_order_qty, base_price_halalas
        Array(tiers).sort_by { |tier| tier["min_quantity"].to_i }.filter_map do |tier|
          quantity = tier["min_quantity"].to_i
          price = (tier["unit_price"].to_d * 100).round.to_i
          next unless quantity > last_quantity && price.positive? && price < last_price

          last_quantity, last_price = quantity, price
          { min_quantity: quantity, unit_price: sar(price) }
        end
      end
  end
end
