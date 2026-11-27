# One line of a quote request. SKU and names are snapshots, so the quote still reads correctly
# after the product is edited or deleted (product_id is then nil).
class QuoteItem < ApplicationRecord
  belongs_to :quote_request, inverse_of: :items
  belongs_to :product, optional: true

  validates :sku_snapshot, :name_ar_snapshot, presence: true
  validates :requested_qty, numericality: { only_integer: true, greater_than_or_equal_to: 1 }
  validates :quoted_qty, numericality: { only_integer: true, greater_than_or_equal_to: 1 }, allow_nil: true
  validates :requested_unit_price_halalas, :quoted_unit_price_halalas, :line_total_halalas,
    numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: true

  def name(locale = I18n.locale)
    (locale.to_sym == :en && name_en_snapshot.presence) || name_ar_snapshot
  end

  # Copies what the buyer saw at request time.
  def self.snapshot(product, requested_qty:, requested_unit_price_halalas:, position: 0)
    new(product: product, position: position, sku_snapshot: product.sku, name_ar_snapshot: product.name_ar,
      name_en_snapshot: product.name_en, requested_qty: requested_qty, requested_unit_price_halalas: requested_unit_price_halalas)
  end
end
