# Row-level security as a second line of defense behind Current.store scoping: while a request has
# app.current_store_id set (see TenantIsolation), tenant tables only return and accept that store's rows.
# With no store set (jobs, console, signup) every row is visible. Superusers bypass RLS, so production
# must connect as an ordinary role.
class EnableTenantRowLevelSecurity < ActiveRecord::Migration[8.1]
  TABLES = %w[catalog_imports categories customers orders page_visits payment_transactions phone_otps
              products quote_requests stock_adjustments users whatsapp_messages].freeze

  STORE = "NULLIF(current_setting('app.current_store_id', true), '')"

  def up
    TABLES.each do |table|
      execute <<~SQL
        ALTER TABLE #{table} ENABLE ROW LEVEL SECURITY;
        ALTER TABLE #{table} FORCE ROW LEVEL SECURITY;
        CREATE POLICY tenant_isolation ON #{table}
          USING (#{STORE} IS NULL OR store_id = #{STORE}::bigint)
          WITH CHECK (#{STORE} IS NULL OR store_id = #{STORE}::bigint);
      SQL
    end
  end

  def down
    TABLES.each do |table|
      execute <<~SQL
        DROP POLICY tenant_isolation ON #{table};
        ALTER TABLE #{table} NO FORCE ROW LEVEL SECURITY;
        ALTER TABLE #{table} DISABLE ROW LEVEL SECURITY;
      SQL
    end
  end
end
