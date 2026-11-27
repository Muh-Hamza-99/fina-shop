# Append-only history of stock changes, written by Inventory::AdjustService.
class StockAdjustment < ApplicationRecord
  belongs_to :store
  belongs_to :product
  belongs_to :user, optional: true

  enum :reason, %w[manual_count order_paid order_canceled pos_sync import].index_by(&:itself), validate: true

  def readonly? = persisted?
end
