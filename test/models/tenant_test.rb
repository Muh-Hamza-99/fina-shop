require "test_helper"

class TenantTest < ActiveSupport::TestCase
  # Superusers bypass row-level security, so read through an ordinary role like production uses.
  setup do
    connection.execute(<<~SQL)
      DO $$ BEGIN
        IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'fina_rls_probe') THEN CREATE ROLE fina_rls_probe NOLOGIN; END IF;
      END $$;
      GRANT SELECT ON ALL TABLES IN SCHEMA public TO fina_rls_probe;
      SET LOCAL ROLE fina_rls_probe;
    SQL
  end

  teardown { connection.execute("RESET ROLE") }

  test "raw SQL in a store's scope can't read another store's rows" do
    ActiveRecord::Base.uncached { check_isolation }
  end

  private
    def check_isolation
      sql = "SELECT count(*) FROM products WHERE store_id = #{stores(:bare).id}"
      assert_operator connection.select_value(sql), :>, 0

      Tenant.with(stores(:elshohail)) do
        assert_equal 0, connection.select_value(sql)
        assert_operator connection.select_value("SELECT count(*) FROM products"), :>, 0
      end
      assert_operator connection.select_value(sql), :>, 0 # restored afterwards
    end

    def connection = ActiveRecord::Base.connection
end
