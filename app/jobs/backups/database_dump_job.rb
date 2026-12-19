module Backups
  # Nightly: dumps the primary database (custom format, compressed) and uploads it as
  # backups/<database>/<timestamp>.dump. Returns the key.
  class DatabaseDumpJob < ApplicationJob
    queue_as :default

    def perform
      database = Backups.db_config[:database]
      key = "backups/#{database}/#{Time.current.utc.strftime("%Y%m%dT%H%M%SZ")}.dump"
      Tempfile.create([ "fina-backup", ".dump" ]) do |file|
        Backups.run!(Backups.pg_env, "pg_dump", "--format=custom", "--no-owner", "--file", file.path, database)
        Backups.service.upload(key, File.open(file.path, "rb"))
      end
      Rails.logger.info("[backup] uploaded #{key}")
      key
    end
  end
end
