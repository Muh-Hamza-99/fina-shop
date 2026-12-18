module Catalog
  # Turns free-form text (a pasted price list, a supplier web page) into import rows with Claude.
  # Rows the model isn't sure about come back flagged so they land in "needs review".
  class AiExtractor
    FIELD = { type: "string" }.freeze
    SCHEMA = {
      type: "object",
      additionalProperties: false,
      required: %w[products],
      properties: {
        products: {
          type: "array",
          items: {
            type: "object",
            additionalProperties: false,
            required: CatalogImportRow::FIELDS + %w[confident],
            properties: CatalogImportRow::FIELDS.to_h { |field| [ field, FIELD ] }.merge("confident" => { type: "boolean" })
          }
        }
      }
    }.freeze

    SYSTEM = <<~PROMPT.freeze
      You extract a wholesale product catalog for a Saudi B2B store from text a merchant gives you.
      Return every distinct product you can find, and nothing that isn't a product (navigation, ads, contact details).

      Fields (use an empty string when the text doesn't say; never invent values):
      - sku: the product code or model number as written. If there is none, leave it empty.
      - name_ar / name_en: the product name in Arabic and English. If only one language is given, translate it
        into the other with a short, natural trade name.
      - description_ar / description_en: one or two sentences from the text's details, in both languages; empty if there are none.
      - price: the wholesale unit price in Saudi riyals as a plain number (e.g. "4500" or "12.50"), no currency
        symbol or thousands separators. Convert Arabic-Indic digits. If the price is in another currency or unclear, leave it empty.
      - min_order_qty: minimum order quantity as a whole number, if stated.
      - category: a short category name in Arabic (the product type, e.g. "خلاطات عجين").
      - stock: available quantity as a whole number, if stated.
      - confident: false if you guessed or translated a name, inferred the price, or the row may be wrong; true otherwise.
    PROMPT

    def self.call(text) = new.call(text)

    def call(text)
      result = Ai.client.json(system: SYSTEM, prompt: "<catalog_source>\n#{text}\n</catalog_source>", schema: SCHEMA)
      Array(result["products"]).map do |product|
        { data: product.slice(*CatalogImportRow::FIELDS), low_confidence: product["confident"] == false }
      end
    end
  end
end
