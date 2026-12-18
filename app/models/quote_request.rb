# A buyer's request for quote (RFQ) and the merchant's quote in reply. Status changes go
# through Quotes::TransitionService (step 21); amounts are integer halalas.
class QuoteRequest < ApplicationRecord
  STATUSES = %w[submitted viewed quoted revised accepted rejected expired converted_to_order].freeze

  belongs_to :store
  belongs_to :customer
  has_many :items, -> { order(:position, :id) }, class_name: "QuoteItem", inverse_of: :quote_request, dependent: :delete_all
  has_many :events, -> { order(:created_at, :id) }, class_name: "QuoteEvent", inverse_of: :quote_request, dependent: :delete_all
  has_one :order, dependent: :nullify
  has_many :whatsapp_messages, dependent: :nullify

  has_secure_token :public_token, length: 32

  enum :status, STATUSES.index_by(&:itself), validate: true

  validates :reference_code, presence: true, uniqueness: { scope: :store_id }
  validate :customer_belongs_to_store

  before_validation :assign_reference_code, on: :create

  def to_param = reference_code

  private
    # Q-<year>-<per-store sequence>, from an atomic counter so concurrent requests never collide.
    def assign_reference_code
      return if reference_code.present? || store.nil?

      sequence = Store.connection.select_value(
        Store.sanitize_sql([ "UPDATE stores SET quote_sequence = quote_sequence + 1 WHERE id = ? RETURNING quote_sequence", store.id ])
      )
      self.reference_code = format("Q-%d-%06d", Date.current.year, sequence)
    end

    def customer_belongs_to_store
      errors.add(:customer, :invalid) if customer && customer.store_id != store_id
    end
end
