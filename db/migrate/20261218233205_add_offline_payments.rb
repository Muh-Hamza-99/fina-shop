class AddOfflinePayments < ActiveRecord::Migration[8.1]
  def change
    change_table :stores, bulk: true do |t|
      t.boolean :accept_bank_transfer, null: false, default: false
      t.boolean :accept_cod, null: false, default: false
      t.string :bank_name
      t.string :bank_account_name
      t.string :iban
    end
    # Days of credit the merchant grants this buyer (net 15/30/60); nil = pay up front.
    add_column :customers, :net_terms_days, :integer
  end
end
