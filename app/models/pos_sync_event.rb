# One message between FinaShop and Fina POS: outbound events (inventory.adjusted, order.paid) waiting
# for or after delivery, and inbound stock updates as received.
class PosSyncEvent < ApplicationRecord
  TYPES = %w[inventory.adjusted order.paid stock.updated].freeze

  belongs_to :store

  enum :status, %w[pending delivered dead received].index_by(&:itself), validate: true
  enum :direction, %w[outbound inbound].index_by(&:itself), validate: true

  validates :event_type, inclusion: { in: TYPES }

  after_commit -> { broadcast_refresh_to store, :pos_sync }
end
