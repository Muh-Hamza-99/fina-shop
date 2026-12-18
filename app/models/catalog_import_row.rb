# One product row of a catalog import. data holds the normalized fields; issues lists what's wrong.
# Blocking issues stop publishing; warnings publish the product as "needs review".
class CatalogImportRow < ApplicationRecord
  FIELDS = %w[sku name_ar name_en description_ar description_en price min_order_qty category stock].freeze
  BLOCKING = %w[name_required sku_required invalid_price invalid_quantity].freeze
  WARNINGS = %w[missing_price missing_category low_confidence].freeze

  belongs_to :catalog_import, inverse_of: :rows
  belongs_to :product, optional: true

  enum :status, %w[ready needs_review published].index_by(&:itself), validate: true

  before_save :check

  def value(field) = data[field.to_s]

  def blocked? = (issues & BLOCKING).any?

  def price_halalas
    Halalas.from_sar(value(:price)) if value(:price).present?
  rescue ArgumentError
    nil
  end

  private
    def check
      self.data = data.slice(*FIELDS).transform_values { |value| value.to_s.strip.presence }.compact
      found = []
      found << "name_required" if value(:name_ar).blank? && value(:name_en).blank?
      found << "sku_required" if value(:sku).blank?
      found << (value(:price).blank? ? "missing_price" : ("invalid_price" unless price_halalas&.positive?))
      found << "invalid_quantity" if %i[min_order_qty stock].any? { |field| value(field).present? && !value(field).match?(/\A\d+\z/) }
      found << "missing_category" if value(:category).blank?
      found << "low_confidence" if low_confidence?
      self.issues = found.compact
      self.status = issues.empty? ? "ready" : "needs_review" unless published?
    end
end
