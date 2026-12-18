class AddLowConfidenceToCatalogImportRows < ActiveRecord::Migration[8.1]
  def change
    add_column :catalog_import_rows, :low_confidence, :boolean, null: false, default: false
  end
end
