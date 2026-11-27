class CreateQuoteRequests < ActiveRecord::Migration[8.1]
  def change
    add_column :stores, :quote_sequence, :integer, default: 0, null: false

    create_table :quote_requests do |t|
      t.references :store, null: false, foreign_key: true
      t.references :customer, null: false, foreign_key: true
      t.string :reference_code, null: false
      t.string :public_token, null: false
      t.string :status, default: "submitted", null: false
      t.text :buyer_notes
      t.text :merchant_notes
      t.text :rejection_reason
      t.bigint :subtotal_halalas, default: 0, null: false
      t.bigint :discount_halalas, default: 0, null: false
      t.bigint :shipping_halalas, default: 0, null: false
      t.bigint :vat_halalas, default: 0, null: false
      t.bigint :total_halalas, default: 0, null: false
      t.datetime :quoted_at
      t.datetime :expires_at
      t.datetime :responded_at

      t.timestamps
    end
    add_index :quote_requests, [ :store_id, :reference_code ], unique: true
    add_index :quote_requests, :public_token, unique: true
    add_index :quote_requests, [ :store_id, :status, :created_at ]

    create_table :quote_items do |t|
      t.references :quote_request, null: false, foreign_key: { on_delete: :cascade }
      t.references :product, foreign_key: { on_delete: :nullify }
      t.integer :position, default: 0, null: false
      t.string :sku_snapshot, null: false
      t.string :name_ar_snapshot, null: false
      t.string :name_en_snapshot
      t.integer :requested_qty, null: false
      t.bigint :requested_unit_price_halalas # nil when the price was hidden ("price on request")
      t.integer :quoted_qty
      t.bigint :quoted_unit_price_halalas
      t.bigint :line_total_halalas

      t.timestamps
    end
    add_check_constraint :quote_items, "requested_qty >= 1", name: "quote_items_requested_qty_positive"

    create_table :quote_events do |t|
      t.references :quote_request, null: false, foreign_key: { on_delete: :cascade }
      t.references :user, foreign_key: { on_delete: :nullify }
      t.string :actor_type, null: false
      t.string :action, null: false
      t.text :note
      t.jsonb :metadata, default: {}, null: false

      t.datetime :created_at, null: false
    end
    add_index :quote_events, [ :quote_request_id, :created_at ]
  end
end
