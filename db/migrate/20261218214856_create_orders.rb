class CreateOrders < ActiveRecord::Migration[8.1]
  def change
    add_column :stores, :order_sequence, :integer, default: 0, null: false

    create_table :orders do |t|
      t.references :store, null: false, foreign_key: true
      t.references :customer, null: false, foreign_key: true
      t.references :quote_request, foreign_key: true, index: { unique: true }
      t.string :number, null: false
      t.string :status, default: "pending_payment", null: false
      t.bigint :subtotal_halalas, default: 0, null: false
      t.bigint :discount_halalas, default: 0, null: false
      t.bigint :shipping_halalas, default: 0, null: false
      t.bigint :vat_halalas, default: 0, null: false
      t.bigint :total_halalas, default: 0, null: false
      t.datetime :paid_at

      t.timestamps
    end
    add_index :orders, [ :store_id, :number ], unique: true
    add_index :orders, [ :store_id, :status, :created_at ]

    create_table :order_items do |t|
      t.references :order, null: false, foreign_key: { on_delete: :cascade }
      t.references :product, foreign_key: { on_delete: :nullify }
      t.integer :position, default: 0, null: false
      t.string :sku_snapshot, null: false
      t.string :name_ar_snapshot, null: false
      t.string :name_en_snapshot
      t.integer :quantity, null: false
      t.bigint :unit_price_halalas, null: false
      t.bigint :line_total_halalas, null: false

      t.timestamps
    end
  end
end
