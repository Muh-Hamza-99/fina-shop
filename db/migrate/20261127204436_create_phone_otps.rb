class CreatePhoneOtps < ActiveRecord::Migration[8.1]
  def change
    create_table :phone_otps do |t|
      t.references :store, null: false, foreign_key: true
      t.string :phone, null: false
      t.string :code_digest, null: false
      t.datetime :expires_at, null: false
      t.integer :attempts, default: 0, null: false
      t.datetime :verified_at

      t.timestamps
    end
    add_index :phone_otps, [ :store_id, :phone, :created_at ]
  end
end
