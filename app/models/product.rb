class Product < ApplicationRecord
  IMAGE_TYPES = %w[image/jpeg image/png image/webp].freeze
  MAX_IMAGE_SIZE = 5.megabytes
  MAX_IMAGES = 8

  belongs_to :store
  belongs_to :category, optional: true
  has_many_attached :images

  # draft: work in progress; needs_review: imported or missing data; active: visible in the store.
  enum :status, %w[draft needs_review active].index_by(&:itself), validate: true

  normalizes :sku, with: ->(sku) { sku.strip.upcase.presence }
  normalizes :name_ar, :name_en, with: ->(value) { value.squish.presence }

  validates :sku, presence: true, uniqueness: { scope: :store_id }, length: { maximum: 64 }
  validates :name_ar, presence: true
  validates :base_price_halalas, numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: true
  validates :min_order_qty, numericality: { only_integer: true, greater_than_or_equal_to: 1 }
  validate :base_price_input_is_valid
  validate :category_belongs_to_store
  validate :ready_to_publish, if: :active?
  validate :images_are_valid

  scope :search, ->(query) {
    term = "%#{sanitize_sql_like(query.to_s.strip)}%"
    where("products.sku ILIKE :term OR products.name_ar ILIKE :term OR products.name_en ILIKE :term", term: term)
  }

  def name(locale = I18n.locale)
    (locale.to_sym == :en && name_en.presence) || name_ar
  end

  # Whether visitors see the price: the product's own setting, else the store default.
  def price_shown?
    show_price.nil? ? store.show_prices_default : show_price
  end

  # Price as typed in the admin form, in SAR (e.g. "1,250.50").
  def base_price
    @base_price_input || (base_price_halalas && format("%.2f", base_price_halalas / 100r))
  end

  def base_price=(value)
    @base_price_input = value
    @base_price_error = false
    self.base_price_halalas = value.blank? ? nil : Halalas.from_sar(value)
  rescue ArgumentError
    @base_price_error = true
  end

  private
    def base_price_input_is_valid
      errors.add(:base_price, :invalid) if @base_price_error
    end

    def category_belongs_to_store
      errors.add(:category_id, :invalid) if category && category.store_id != store_id
    end

    # Publishing rule: no active products with a missing price (when shown) or no category.
    def ready_to_publish
      errors.add(:base_price, :required_to_publish) if price_shown? && base_price_halalas.to_i <= 0
      errors.add(:category_id, :required_to_publish) if category.nil?
    end

    def images_are_valid
      errors.add(:images, :too_many, count: MAX_IMAGES) if images.size > MAX_IMAGES
      images.each do |image|
        errors.add(:images, :invalid_type) unless image.content_type.in?(IMAGE_TYPES)
        errors.add(:images, :too_large) if image.byte_size > MAX_IMAGE_SIZE
      end
    end
end
