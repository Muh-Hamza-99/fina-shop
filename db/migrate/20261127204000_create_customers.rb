class CreateCustomers < ActiveRecord::Migration[8.1]
  def change
    create_table :customers do |t|
      t.references :store, null: false, foreign_key: true
      t.string :phone, null: false
      t.string :name
      t.string :company_name
      t.string :vat_number
      t.jsonb :address, default: {}, null: false

      t.timestamps
    end
    add_index :customers, [ :store_id, :phone ], unique: true
  end
end
