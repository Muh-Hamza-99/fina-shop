class Admin::CatalogImportsController < Admin::BaseController
  before_action :set_import, only: %i[show publish]

  def new
    @catalog_import = Current.store.catalog_imports.new
  end

  def create
    @catalog_import = Current.store.catalog_imports.new(source_kind: "file", file: params.dig(:catalog_import, :file), user: Current.user)
    if @catalog_import.save
      Catalog::ParseImportJob.perform_later(@catalog_import)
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
    redirect_to admin_catalog_import_path(@catalog_import), notice: t(".published", count: count)
  end

  private
    def set_import
      @catalog_import = Current.store.catalog_imports.find(params[:id])
    end
end
