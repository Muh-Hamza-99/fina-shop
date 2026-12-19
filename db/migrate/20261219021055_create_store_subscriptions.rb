class CreateStoreSubscriptions < ActiveRecord::Migration[8.1]
  def change
    # The store's paid plan with the billing provider. stores.subscription_status stays the single
    # status the app checks; this row holds the provider's ids and billing period.
    create_table :store_subscriptions do |t|
      t.references :store, null: false, foreign_key: true, index: { unique: true }
      t.string :plan, null: false
      t.string :provider, null: false
      t.string :external_customer_id
      t.string :external_subscription_id, index: { unique: true }
      t.datetime :current_period_end
      t.boolean :cancel_at_period_end, null: false, default: false
      t.datetime :last_event_at # newest provider event applied; older, late-arriving events are ignored
      t.timestamps
    end

    reversible do |dir|
      dir.up do
        store = "NULLIF(current_setting('app.current_store_id', true), '')"
        execute <<~SQL
          ALTER TABLE store_subscriptions ENABLE ROW LEVEL SECURITY;
          ALTER TABLE store_subscriptions FORCE ROW LEVEL SECURITY;
          CREATE POLICY tenant_isolation ON store_subscriptions
            USING (#{store} IS NULL OR store_id = #{store}::bigint)
            WITH CHECK (#{store} IS NULL OR store_id = #{store}::bigint);
        SQL
      end
    end
  end
end
