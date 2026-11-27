# Volume pricing: from min_quantity units up, each unit costs unit_price_halalas.
# Below a product's first tier, its base price applies.
class PriceTier < ApplicationRecord
  include SarPriceAttribute

  belongs_to :product, inverse_of: :price_tiers

  sar_price_attribute :unit_price

  validates :min_quantity, numericality: { only_integer: true, greater_than_or_equal_to: 2 }
  validates :unit_price_halalas, numericality: { only_integer: true, greater_than: 0 }, unless: -> { errors.include?(:unit_price) }
end
