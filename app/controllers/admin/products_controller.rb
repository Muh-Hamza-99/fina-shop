class Admin::ProductsController < Admin::BaseController
  before_action :set_product, only: %i[ edit update destroy ]

  def index
    @products = Current.store.products.includes(:category, :price_tiers, images_attachments: :blob).order(updated_at: :desc)
    @products = @products.search(params[:q]) if params[:q].present?
    @products = @products.where(status: params[:status]) if Product.statuses.key?(params[:status])
    @products = @products.where(category_id: params[:category_id]) if params[:category_id].present?
  end

  def new
    return redirect_to(admin_products_path, alert: t(".plan_limit", count: PlanPolicy.new(Current.store).product_limit)) unless PlanPolicy.new(Current.store).can_add_products?

    @product = Current.store.products.new
  end

  def create
    @product = Current.store.products.new(product_params)

    if @product.save
      redirect_to admin_products_path, notice: t(".created")
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @product.update(product_params)
      redirect_to admin_products_path, notice: t(".updated")
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @product.destroy!
    redirect_to admin_products_path, notice: t(".destroyed"), status: :see_other
  end

  private
    def set_product
      @product = Current.store.products.find(params[:id])
    end

    # images[] holds the signed ids of photos to keep plus any new uploads, so unticking a photo removes it.
    def product_params
      params.expect(product: [ :sku, :external_pos_sku, :name_ar, :name_en, :description_ar, :description_en, :category_id, :base_price,
                               :min_order_qty, :show_price, :featured, :status, images: [],
                               price_tiers_attributes: [ [ :id, :min_quantity, :unit_price, :_destroy ] ] ])
    end
end
