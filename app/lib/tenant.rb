# Scopes the database connection to one store for row-level security (app.current_store_id; see the
# EnableTenantRowLevelSecurity migration). The previous value is restored, so pooled connections
# never carry a store into the next request or job.
module Tenant
  def self.with(store)
    connection = ActiveRecord::Base.connection
    previous = connection.select_value("SELECT current_setting('app.current_store_id', true)")
    set(connection, store&.id)
    yield
  ensure
    set(connection, previous) if connection
  end

  def self.set(connection, store_id)
    connection.select_value(ActiveRecord::Base.sanitize_sql([ "SELECT set_config('app.current_store_id', ?, false)", store_id.to_s ]))
  end
  private_class_method :set
end
