# Adds, updates and removes quote cart lines. Turbo Stream responses update the page in place;
# plain HTML falls back to redirects.
class Storefront::CartItemsController < Storefront::BaseController
  # Single product (product_id + quantity) or many from the quick order grid (items: { product_id => quantity }).
  def create
    quantities = requested_quantities.select { |_, quantity| quantity.positive? }
    products = visible_products.where(id: quantities.keys).to_a
    products.each { |product| quote_cart.add(product, quantities[product.id.to_s]) }
    added = products.size

    if added.zero?
      redirect_back_or_to storefront_cart_path, alert: t(".nothing_added")
    elsif params[:items].present?
      redirect_to storefront_cart_path, notice: t(".added_many", count: added)
    else
      respond_to do |format|
        format.turbo_stream { render turbo_stream: [ turbo_stream.toast(t(".added")), cart_count_stream ] }
        format.html { redirect_back_or_to storefront_cart_path, notice: t(".added") }
      end
    end
  end

  def update
    quote_cart.set(product, params[:quantity])
    respond_with_cart
  end

  def destroy
    quote_cart.remove(product)
    respond_with_cart
  end

  private
    # { "product_id" => quantity } from either form.
    def requested_quantities
      if params[:items].present?
        items = params.require(:items)
        items.permit(*items.keys).to_h.transform_values(&:to_i)
      else
        { params[:product_id].to_s => params[:quantity].to_i }
      end
    end

    def product
      @product ||= Current.store.products.find(params[:id])
    end

    def respond_with_cart
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: [ turbo_stream.replace("quote_cart", partial: "storefront/carts/cart", locals: { pricing: quote_cart.pricing }), cart_count_stream ]
        end
        format.html { redirect_to storefront_cart_path }
      end
    end

    def cart_count_stream
      turbo_stream.replace("cart_count", partial: "storefront/shared/cart_count")
    end
end
