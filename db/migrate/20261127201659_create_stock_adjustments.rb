class CreateStockAdjustments < ActiveRecord::Migration[8.1]
  def change
    create_table :stock_adjustments do |t|
      t.references :store, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: { on_delete: :cascade }
      t.references :user, foreign_key: { on_delete: :nullify }
      t.integer :delta, null: false
      t.integer :quantity_after, null: false
      t.string :reason, null: false

      t.datetime :created_at, null: false
    end
    add_index :stock_adjustments, [ :product_id, :created_at ]
  end
end
