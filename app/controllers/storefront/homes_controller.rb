class Storefront::HomesController < Storefront::BaseController
  def show
    @featured = visible_products.where(featured: true).order(updated_at: :desc).limit(8)
    @products = visible_products.order(updated_at: :desc)
  end
end
