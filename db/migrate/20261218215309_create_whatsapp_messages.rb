class CreateWhatsappMessages < ActiveRecord::Migration[8.1]
  def change
    create_table :whatsapp_messages do |t|
      t.references :store, null: false, foreign_key: true
      t.references :quote_request, foreign_key: { on_delete: :nullify }
      t.string :wa_message_id, index: { unique: true }
      t.string :direction, null: false
      t.string :phone, null: false # the buyer's number, whichever direction
      t.string :delivery_status, default: "queued", null: false
      t.string :message_kind, default: "text", null: false
      t.text :body
      t.jsonb :raw_payload, default: {}, null: false

      t.timestamps
    end
    add_index :whatsapp_messages, [ :store_id, :phone, :created_at ]
  end
end
