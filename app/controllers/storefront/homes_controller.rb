class Storefront::HomesController < Storefront::BaseController
  after_action :track_visit, only: :show
  def show
    @featured = visible_products.where(featured: true).order(updated_at: :desc).limit(8)
    @products = visible_products.order(updated_at: :desc)
  end
end
