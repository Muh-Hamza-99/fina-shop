class Storefront::QuickOrdersController < Storefront::BaseController
  def show
    @products = visible_products.order(:name_ar)
    @products = @products.search(params[:q]) if params[:q].present?
    @products = @products.where(category_id: params[:category_id]) if params[:category_id].present?
  end
end
