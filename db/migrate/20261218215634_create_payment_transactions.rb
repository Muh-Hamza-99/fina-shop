class CreatePaymentTransactions < ActiveRecord::Migration[8.1]
  def change
    create_table :payment_transactions do |t|
      t.references :store, null: false, foreign_key: true
      t.references :order, null: false, foreign_key: true
      t.string :provider, null: false       # fina_pay, moyasar, tabby, demo, offline
      t.string :method_type, null: false    # fina_pay, mada, apple_pay, stc_pay, tabby, bank_transfer, cod
      t.string :external_id
      t.string :status, default: "initiated", null: false
      t.bigint :amount_halalas, null: false
      t.string :currency, default: "SAR", null: false
      t.string :checkout_url
      t.string :idempotency_key, null: false
      t.jsonb :metadata, default: {}, null: false
      t.jsonb :raw_response, default: {}, null: false
      t.datetime :paid_at

      t.timestamps
    end
    add_index :payment_transactions, [ :provider, :external_id ], unique: true
    add_index :payment_transactions, :idempotency_key, unique: true
  end
end
