class Storefront::ProductsController < Storefront::BaseController
  def show
    @product = visible_products.find(params[:id])
  end
end
