# One attempt to pay an order through a payment rail. Settled by Payments::SettleOrderService.
class PaymentTransaction < ApplicationRecord
  METHOD_TYPES = %w[fina_pay mada apple_pay stc_pay tabby bank_transfer cod net_terms].freeze
  OFFLINE_METHODS = %w[bank_transfer cod net_terms].freeze

  belongs_to :store
  belongs_to :order

  # Bank transfer receipt uploaded by the buyer.
  has_one_attached :receipt

  enum :status, %w[initiated requires_action authorized captured paid failed refunded canceled].index_by(&:itself), validate: true

  validates :provider, :idempotency_key, presence: true
  validates :method_type, inclusion: { in: METHOD_TYPES }
  validates :amount_halalas, numericality: { only_integer: true, greater_than: 0 }

  validate :receipt_is_valid

  before_validation { self.idempotency_key ||= SecureRandom.uuid }

  scope :awaiting_offline, -> { where(provider: "offline", status: "requires_action") }

  def offline? = provider == "offline"

  # Net terms: when the buyer has to pay by.
  def due_on = metadata["due_on"]&.to_date

  private
    def receipt_is_valid
      return unless receipt.attached?

      errors.add(:receipt, :invalid_type) unless receipt.content_type.in?(Product::IMAGE_TYPES + %w[application/pdf])
      errors.add(:receipt, :too_large) if receipt.byte_size > 10.megabytes
    end
end
