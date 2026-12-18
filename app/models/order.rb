# An order created when a buyer accepts a quotation; amounts copied from the quote, in halalas.
class Order < ApplicationRecord
  belongs_to :store
  belongs_to :customer
  belongs_to :quote_request, optional: true
  has_many :items, -> { order(:position, :id) }, class_name: "OrderItem", inverse_of: :order, dependent: :delete_all
  has_many :payment_transactions, dependent: :destroy

  enum :status, %w[pending_payment paid fulfilled canceled].index_by(&:itself), validate: true

  validates :number, presence: true, uniqueness: { scope: :store_id }

  before_validation :assign_number, on: :create

  def to_param = number

  def self.from_quote!(quote_request)
    create!(store: quote_request.store, customer: quote_request.customer, quote_request: quote_request,
      **quote_request.slice(:subtotal_halalas, :discount_halalas, :shipping_halalas, :vat_halalas, :total_halalas).symbolize_keys) do |order|
      quote_request.items.each do |item|
        order.items.build(product_id: item.product_id, position: item.position, sku_snapshot: item.sku_snapshot,
          name_ar_snapshot: item.name_ar_snapshot, name_en_snapshot: item.name_en_snapshot, quantity: item.quoted_qty,
          unit_price_halalas: item.quoted_unit_price_halalas, line_total_halalas: item.line_total_halalas)
      end
    end
  end

  private
    # O-<year>-<per-store sequence>, from an atomic counter like quote reference codes.
    def assign_number
      return if number.present? || store.nil?

      sequence = Store.connection.select_value(
        Store.sanitize_sql([ "UPDATE stores SET order_sequence = order_sequence + 1 WHERE id = ? RETURNING order_sequence", store.id ])
      )
      self.number = format("O-%d-%06d", Date.current.year, sequence)
    end
end
