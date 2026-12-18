class Storefront::ProductsController < Storefront::BaseController
  after_action -> { track_visit(product: @product) }, only: :show

  def show
    @product = visible_products.find(params[:id])
  end
end
