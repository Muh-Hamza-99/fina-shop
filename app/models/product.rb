class Product < ApplicationRecord
  include SarPriceAttribute

  IMAGE_TYPES = %w[image/jpeg image/png image/webp].freeze
  MAX_IMAGE_SIZE = 5.megabytes
  MAX_IMAGES = 8

  belongs_to :store
  belongs_to :category, optional: true
  has_many_attached :images
  has_many :price_tiers, -> { order(:min_quantity) }, dependent: :delete_all, inverse_of: :product
  # stock_qty is only changed through Inventory::AdjustService (never permitted in forms).
  has_many :stock_adjustments, dependent: :delete_all
  # Quote items keep snapshots, so deleting a product just unlinks them (DB nullify).
  has_many :quote_items, dependent: nil
  has_many :order_items, dependent: nil
  accepts_nested_attributes_for :price_tiers, allow_destroy: true,
    reject_if: ->(attributes) { attributes.values_at("min_quantity", "unit_price").all?(&:blank?) }

  sar_price_attribute :base_price

  # draft: work in progress; needs_review: imported or missing data; active: visible in the store.
  enum :status, %w[draft needs_review active].index_by(&:itself), validate: true

  normalizes :sku, with: ->(sku) { sku.strip.upcase.presence }
  normalizes :external_pos_sku, with: ->(sku) { sku.strip.presence }
  normalizes :name_ar, :name_en, with: ->(value) { value.squish.presence }

  validate :within_plan, on: :create
  validates :external_pos_sku, uniqueness: { scope: :store_id }, length: { maximum: 64 }, allow_nil: true
  validates :sku, presence: true, uniqueness: { scope: :store_id }, length: { maximum: 64 }
  validates :name_ar, presence: true
  validates :base_price_halalas, numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: true
  validates :min_order_qty, numericality: { only_integer: true, greater_than_or_equal_to: 1 }
  validate :price_tiers_are_consistent
  validate :category_belongs_to_store
  validate :ready_to_publish, if: :active?
  validate :images_are_valid

  # Shown on the storefront: active, in a visible category.
  scope :visible, -> { active.joins(:category).where(categories: { active: true }) }

  scope :search, ->(query) {
    term = "%#{sanitize_sql_like(query.to_s.strip)}%"
    where("products.sku ILIKE :term OR products.name_ar ILIKE :term OR products.name_en ILIKE :term", term: term)
  }

  def name(locale = I18n.locale)
    (locale.to_sym == :en && name_en.presence) || name_ar
  end

  def description(locale = I18n.locale)
    locale.to_sym == :en ? description_en.presence || description_ar : description_ar.presence || description_en
  end

  # Whether visitors see the price: the product's own setting, else the store default.
  def price_shown?
    show_price.nil? ? store.show_prices_default : show_price
  end

  # Unit price for a quantity: the highest tier it reaches, else the base price.
  def unit_price_halalas_for(quantity)
    tier = price_tiers.select { |tier| tier.min_quantity <= quantity }.max_by(&:min_quantity)
    tier ? tier.unit_price_halalas : base_price_halalas
  end

  private
    # Tiers need a base price (it covers quantities below the first tier), one tier per quantity,
    # and each tier must cost less than the base price and any smaller tier.
    def price_tiers_are_consistent
      tiers = price_tiers.reject(&:marked_for_destruction?).select { |tier| tier.min_quantity && tier.unit_price_halalas }
      return if tiers.empty?

      return errors.add(:price_tiers, :requires_base_price) if base_price_halalas.nil?
      return errors.add(:price_tiers, :duplicate_quantity) if tiers.map(&:min_quantity).uniq.size < tiers.size

      prices = [ base_price_halalas, *tiers.sort_by(&:min_quantity).map(&:unit_price_halalas) ]
      errors.add(:price_tiers, :must_decrease) unless prices.each_cons(2).all? { |higher, lower| lower < higher }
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

    def within_plan
      policy = PlanPolicy.new(store) if store
      errors.add(:base, :plan_limit, count: policy.product_limit) if policy && !policy.can_add_products?
    end
end
