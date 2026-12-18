class AddPosSync < ActiveRecord::Migration[8.1]
  def change
    change_table :stores, bulk: true do |t|
      t.boolean :pos_sync_enabled, null: false, default: false
      t.string :pos_endpoint_url # blank = the built-in POS simulator
      t.string :pos_secret       # signs outbound events and verifies the POS stock webhook
      t.boolean :pos_simulator_offline, null: false, default: false # demo: make the simulator fail deliveries
    end

    # The POS's own code for a product, when it differs from our SKU.
    add_column :products, :external_pos_sku, :string
    add_index :products, %i[store_id external_pos_sku], unique: true, where: "external_pos_sku IS NOT NULL"

    # Outbox of events for Fina POS; "dead" rows are the dead-letter queue, retried from the admin.
    create_table :pos_sync_events do |t|
      t.references :store, null: false, foreign_key: true
      t.string :direction, null: false, default: "outbound"
      t.string :event_type, null: false
      t.jsonb :payload, null: false, default: {}
      t.string :status, null: false, default: "pending"
      t.integer :attempts, null: false, default: 0
      t.text :last_error
      t.datetime :delivered_at
      t.timestamps
    end
    add_index :pos_sync_events, %i[store_id status created_at]

    reversible do |dir|
      dir.up do
        store = "NULLIF(current_setting('app.current_store_id', true), '')"
        execute <<~SQL
          ALTER TABLE pos_sync_events ENABLE ROW LEVEL SECURITY;
          ALTER TABLE pos_sync_events FORCE ROW LEVEL SECURITY;
          CREATE POLICY tenant_isolation ON pos_sync_events
            USING (#{store} IS NULL OR store_id = #{store}::bigint)
            WITH CHECK (#{store} IS NULL OR store_id = #{store}::bigint);
        SQL
      end
    end
  end
end
