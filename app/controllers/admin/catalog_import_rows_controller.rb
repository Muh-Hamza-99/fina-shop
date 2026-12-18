# Inline fixes to an import row before publishing (rendered inside the row's Turbo Frame).
class Admin::CatalogImportRowsController < Admin::BaseController
  before_action :set_row

  def edit
  end

  def update
    @row.update!(data: @row.data.merge(params.expect(row: CatalogImportRow::FIELDS)), low_confidence: false)
    render partial: "admin/catalog_imports/row", locals: { row: @row }
  end

  private
    def set_row
      @row = CatalogImportRow.joins(:catalog_import).where(catalog_imports: { store_id: Current.store.id }).find(params[:id])
    end
end
