class Admin::CatalogImportsController < Admin::BaseController
  rate_limit to: 20, within: 1.hour, only: :create, by: -> { Current.store.id },
    with: -> { redirect_to new_admin_catalog_import_path, alert: t("admin.flash.rate_limited") }
  before_action :set_import, only: %i[show publish]

  def new
    @catalog_import = Current.store.catalog_imports.new(source_kind: params[:source].presence_in(CatalogImport.source_kinds.keys) || "file")
  end

  def create
    @catalog_import = Current.store.catalog_imports.new(import_params.merge(user: Current.user))
    if @catalog_import.save
      (@catalog_import.source_file? ? Catalog::ParseImportJob : Catalog::AiImportJob).perform_later(@catalog_import)
      redirect_to admin_catalog_import_path(@catalog_import)
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @filter = params[:filter] == "needs_review" ? "needs_review" : "all"
    @rows = @catalog_import.rows.includes(:product)
    @rows = @rows.needs_review if @filter == "needs_review"
  end

  def publish
    count = Catalog::Publisher.call(@catalog_import)
    flash[:alert] = t(".plan_limit", count: PlanPolicy.new(Current.store).product_limit) unless PlanPolicy.new(Current.store).can_add_products?
    redirect_to admin_catalog_import_path(@catalog_import), notice: t(".published", count: count)
  end

  private
    def import_params
      permitted = params.expect(catalog_import: %i[source_kind file source_text])
      permitted[:source_kind] = "file" unless permitted[:source_kind].in?(CatalogImport.source_kinds.keys)
      permitted
    end

    def set_import
      @catalog_import = Current.store.catalog_imports.find(params[:id])
    end
end
