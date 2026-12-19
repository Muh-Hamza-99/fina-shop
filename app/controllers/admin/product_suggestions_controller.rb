# AI-drafted descriptions and volume tiers for the product form (nothing is saved here).
class Admin::ProductSuggestionsController < Admin::BaseController
  # Each call costs an AI request.
  rate_limit to: 30, within: 10.minutes, by: -> { Current.store.id }, with: -> { head :too_many_requests }
  def create
    product = Current.store.products.new(product_params.except(:category_id))
    category = Current.store.categories.find_by(id: product_params[:category_id])

    if product.name_ar.blank? && product.name_en.blank?
      @error = t(".name_required")
    else
      @suggestion = Catalog::CopySuggester.call(name_ar: product.name_ar, name_en: product.name_en, sku: product.sku,
        category: category&.name_ar, base_price_halalas: product.base_price_halalas, min_order_qty: product.min_order_qty || 1,
        description: product.description_ar.presence || product.description_en)
    end
  rescue Ai::Error => error
    Rails.logger.warn("AI suggestion failed: #{error.message}")
    @error = t(".failed")
  ensure
    render turbo_stream: turbo_stream.update("ai_suggestion", partial: "admin/products/ai_suggestion", locals: { suggestion: @suggestion, error: @error })
  end

  private
    def product_params
      params.fetch(:product, {}).permit(:name_ar, :name_en, :sku, :category_id, :base_price, :min_order_qty, :description_ar, :description_en)
    end
end
