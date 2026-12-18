# A wholesale buyer of one store, identified by phone number (no password or required email).
class Customer < ApplicationRecord
  ADDRESS_FIELDS = %i[region city district street building_number postal_code].freeze

  belongs_to :store
  has_many :quote_requests, dependent: :restrict_with_error
  has_many :orders, dependent: :restrict_with_error

  store_accessor :address, *ADDRESS_FIELDS

  normalizes :phone, with: ->(value) { PhoneNumber.normalize(value) }
  normalizes :name, :company_name, with: ->(value) { value.squish.presence }
  normalizes :email, with: ->(value) { value.strip.downcase.presence }
  normalizes :vat_number, with: ->(value) { value.gsub(/\s/, "").presence }

  validates :phone, presence: true, format: { with: PhoneNumber::E164 }, uniqueness: { scope: :store_id }
  NET_TERMS = [ 15, 30, 60 ].freeze
  validates :net_terms_days, inclusion: { in: NET_TERMS }, allow_nil: true
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_nil: true
  validates :vat_number, format: { with: /\A3\d{13}3\z/ }, allow_nil: true

  scope :search, ->(query) {
    term = "%#{sanitize_sql_like(query.to_s.strip)}%"
    where("customers.phone ILIKE :term OR customers.name ILIKE :term OR customers.company_name ILIKE :term", term: term)
  }

  def display_name
    name.presence || company_name.presence || phone
  end
end
