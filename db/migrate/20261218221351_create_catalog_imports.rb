class CreateCatalogImports < ActiveRecord::Migration[8.1]
  def change
    create_table :catalog_imports do |t|
      t.references :store, null: false, foreign_key: true
      t.references :user, foreign_key: { on_delete: :nullify }
      t.string :source_kind, default: "file", null: false # file, url, text
      t.text :source_text                                   # pasted text or URL for AI imports
      t.string :status, default: "pending", null: false     # pending, processing, review, completed, failed
      t.text :error

      t.timestamps
    end

    create_table :catalog_import_rows do |t|
      t.references :catalog_import, null: false, foreign_key: { on_delete: :cascade }
      t.references :product, foreign_key: { on_delete: :nullify }
      t.integer :position, default: 0, null: false
      t.jsonb :data, default: {}, null: false
      t.jsonb :issues, default: [], null: false
      t.string :status, default: "needs_review", null: false # ready, needs_review, published

      t.timestamps
    end
  end
end
