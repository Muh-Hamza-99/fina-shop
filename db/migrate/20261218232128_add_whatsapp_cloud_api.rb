class AddWhatsappCloudApi < ActiveRecord::Migration[8.1]
  def change
    # The store's Cloud API phone number id: inbound webhooks are routed to the store by it.
    add_column :stores, :whatsapp_phone_number_id, :string
    add_index :stores, :whatsapp_phone_number_id, unique: true

    # Raw provider webhooks, stored once (by a digest of the body) and processed in a job.
    create_table :webhook_events do |t|
      t.string :provider, null: false
      t.string :external_id, null: false
      t.jsonb :payload, null: false, default: {}
      t.datetime :processed_at
      t.text :error
      t.timestamps
    end
    add_index :webhook_events, %i[provider external_id], unique: true
  end
end
