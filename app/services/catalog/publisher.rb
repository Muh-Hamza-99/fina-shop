module Catalog
  # Publishes an import's unblocked rows as products, updating existing products with the same SKU.
  # Rows with warnings (no price, no category) become "needs review" products instead of active ones.
  class Publisher
    def self.call(catalog_import) = new(catalog_import).call

    def initialize(catalog_import)
      @import, @store = catalog_import, catalog_import.store
    end

    # Returns the number of rows published.
    def call
      published = 0
      CatalogImport.transaction do
        @import.rows.reject { |row| row.published? || row.blocked? }.each do |row|
          product = @store.products.find_or_initialize_by(sku: row.value(:sku).upcase)
          next if product.new_record? && !PlanPolicy.new(@store).can_add_products? # left for after an upgrade
          product.assign_attributes(attributes_for(row, product))
          product.status = row.issues.empty? ? "active" : "needs_review"
          product.save!
          Inventory::AdjustService.call(product: product, set_to: row.value(:stock).to_i, reason: "import") if row.value(:stock).present?
          row.update!(status: "published", product: product)
          published += 1
        end
        @import.update!(status: "completed") if @import.rows.all?(&:published?)
      end
      published
    end

    private
      def attributes_for(row, product)
        {
          name_ar: row.value(:name_ar) || row.value(:name_en), name_en: row.value(:name_en), description_ar: row.value(:description_ar),
          description_en: row.value(:description_en), base_price_halalas: row.price_halalas || product.base_price_halalas,
          min_order_qty: row.value(:min_order_qty)&.to_i || product.min_order_qty || 1, category: category_for(row.value(:category)) || product.category
        }.compact
      end

      def category_for(name)
        return if name.blank?

        @store.categories.where("LOWER(name_ar) = :name OR LOWER(name_en) = :name", name: name.downcase).first ||
          @store.categories.create!(name_ar: name)
      end
  end
end
