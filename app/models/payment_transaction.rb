# One attempt to pay an order through a payment rail. Settled by Payments::SettleOrderService.
class PaymentTransaction < ApplicationRecord
  METHOD_TYPES = %w[fina_pay mada apple_pay stc_pay tabby bank_transfer cod].freeze

  belongs_to :store
  belongs_to :order

  enum :status, %w[initiated requires_action authorized captured paid failed refunded canceled].index_by(&:itself), validate: true

  validates :provider, :idempotency_key, presence: true
  validates :method_type, inclusion: { in: METHOD_TYPES }
  validates :amount_halalas, numericality: { only_integer: true, greater_than: 0 }

  before_validation { self.idempotency_key ||= SecureRandom.uuid }
end
