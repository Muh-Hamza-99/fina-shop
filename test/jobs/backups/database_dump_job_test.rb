require "test_helper"

class Backups::DatabaseDumpJobTest < ActiveSupport::TestCase
  # pg_dump only sees committed rows, so run outside the test transaction (fixtures are committed).
  self.use_transactional_tests = false

  test "restore drill: a nightly dump restores into a scratch database with the same data" do
    skip "pg_dump not on PATH" unless system("command -v pg_dump > /dev/null")

    key = Backups::DatabaseDumpJob.perform_now
    scratch = "fina_shop_restore_check_#{Process.pid}"
    Backups::Restore.call(key: key, database: scratch)

    restored, _ = Open3.capture2(Backups.pg_env, "psql", "-At", "-d", scratch, "-c", "SELECT count(*) FROM stores; SELECT count(*) FROM pg_policies")
    assert_equal [ Store.count, 14 ], restored.split.map(&:to_i)
  ensure
    Open3.capture2e(Backups.pg_env, "dropdb", "--if-exists", scratch) if scratch
    Backups.service.delete(key) if key
  end

  test "never restores over the live database" do
    assert_raises(Backups::Error) { Backups::Restore.call(key: "x", database: Backups.db_config[:database]) }
  end
end
