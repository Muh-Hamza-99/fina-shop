module Backups
  # Restores a dump into a database (created if missing), e.g. a scratch database for the restore
  # drill. Never point it at the live database.
  #
  #   Backups::Restore.call(key: "backups/fina_shop_production/20261219T030000Z.dump", database: "fina_restore_check")
  module Restore
    def self.call(key:, database:)
      raise Error, "refusing to restore over the live database" if database == Backups.db_config[:database]

      env = Backups.pg_env
      Tempfile.create([ "fina-restore", ".dump" ]) do |file|
        file.binmode
        Backups.service.download(key) { |chunk| file.write(chunk) }
        file.flush
        Open3.capture2e(env, "createdb", database) # fine if it already exists
        Backups.run!(env, "pg_restore", "--no-owner", "--clean", "--if-exists", "--dbname", database, file.path)
      end
    end
  end
end
