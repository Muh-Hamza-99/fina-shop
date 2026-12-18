class Storefront::CategoriesController < Storefront::BaseController
  after_action :track_visit, only: :show
  def show
    @category = Current.store.categories.where(active: true).find(params[:id])
    @subcategories = @category.children.select(&:active?)
    category_ids = @category.self_and_descendants.select(&:active?).map(&:id)
    @products = visible_products.where(category_id: category_ids).order(:name_ar)
  end
end
