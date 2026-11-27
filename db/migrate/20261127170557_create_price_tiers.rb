class CreatePriceTiers < ActiveRecord::Migration[8.1]
  def change
    create_table :price_tiers do |t|
      t.references :product, null: false, foreign_key: { on_delete: :cascade }
      t.integer :min_quantity, null: false
      t.bigint :unit_price_halalas, null: false

      t.timestamps
    end
    # Deferred so swapping or replacing tier quantities in one form submit doesn't trip it mid-save.
    add_unique_constraint :price_tiers, [ :product_id, :min_quantity ], deferrable: :deferred
    add_check_constraint :price_tiers, "min_quantity >= 2", name: "price_tiers_min_quantity_at_least_two"
    add_check_constraint :price_tiers, "unit_price_halalas > 0", name: "price_tiers_price_positive"
  end
end
