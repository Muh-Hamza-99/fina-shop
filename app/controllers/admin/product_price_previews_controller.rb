# Live price preview on the product form: prices a quantity with the form's unsaved
# base price, MOQ and tiers, using the same calculator as quotes.
class Admin::ProductPricePreviewsController < Admin::BaseController
  def create
    @product = Current.store.products.new(base_price: pricing_params[:base_price], min_order_qty: pricing_params[:min_order_qty])
    tier_params.each { |tier| @product.price_tiers.build(min_quantity: tier[:min_quantity], unit_price: tier[:unit_price]) }
    @quantity = Integer(params[:preview_quantity], exception: false)

    @product.validate
    @pricing_error = @product.errors.messages_for(:base_price).first || @product.errors.messages_for(:price_tiers).first ||
      @product.price_tiers.flat_map { |tier| tier.errors.messages_for(:unit_price) + tier.errors.messages_for(:min_quantity) }.first
    @result = Wholesale::QuotePricingCalculator.call(lines: [ { product: @product, quantity: @quantity } ]) if @quantity && @pricing_error.nil?

    render turbo_stream: turbo_stream.replace("price_preview", partial: "admin/products/price_preview",
      locals: { product: @product, quantity: @quantity, result: @result, pricing_error: @pricing_error })
  end

  private
    def pricing_params
      params.fetch(:product, {}).permit(:base_price, :min_order_qty, price_tiers_attributes: [ :id, :min_quantity, :unit_price, :_destroy ])
    end

    # New and existing tiers alike, minus removed and blank rows (ids are ignored: this product is never saved).
    def tier_params
      tiers = pricing_params.to_h.fetch("price_tiers_attributes", {}).values
      tiers.reject { |tier| tier["_destroy"] == "1" || tier.values_at("min_quantity", "unit_price").all?(&:blank?) }
           .map { |tier| tier.slice("min_quantity", "unit_price").symbolize_keys }
    end
end
