class CreateProducts < ActiveRecord::Migration[8.1]
  def change
    create_table :products do |t|
      t.references :store, null: false, foreign_key: true
      t.references :category, foreign_key: { on_delete: :nullify }
      t.string :sku, null: false
      t.string :name_ar, null: false
      t.string :name_en
      t.text :description_ar
      t.text :description_en
      t.bigint :base_price_halalas
      t.integer :min_order_qty, default: 1, null: false
      t.boolean :show_price # nil = use the store's default
      t.boolean :featured, default: false, null: false
      t.string :status, default: "draft", null: false

      t.timestamps
    end
    add_index :products, [ :store_id, :sku ], unique: true
    add_index :products, [ :store_id, :status ]
    add_check_constraint :products, "base_price_halalas >= 0", name: "products_price_not_negative"
    add_check_constraint :products, "min_order_qty >= 1", name: "products_moq_positive"
  end
end
