class AddStockToProducts < ActiveRecord::Migration[8.1]
  def change
    add_column :products, :stock_qty, :integer, default: 0, null: false
    add_check_constraint :products, "stock_qty >= 0", name: "products_stock_not_negative"
  end
end
