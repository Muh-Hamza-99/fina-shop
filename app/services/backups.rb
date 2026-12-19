# Database backups: pg_dump of the primary database to object storage, and restores from it.
# Storage is an Active Storage service (config.x.backup_service): backups_s3 in production.
module Backups
  class Error < StandardError; end

  def self.service = ActiveStorage::Blob.services.fetch(Rails.configuration.x.backup_service)

  def self.db_config = ActiveRecord::Base.configurations.configs_for(env_name: Rails.env, name: "primary").configuration_hash

  # libpq settings for pg_dump/pg_restore from the app's database config.
  def self.pg_env(config = db_config)
    { "PGHOST" => config[:host], "PGPORT" => config[:port]&.to_s, "PGUSER" => config[:username], "PGPASSWORD" => config[:password] }.compact
  end

  def self.run!(env, *command)
    output, status = Open3.capture2e(env, *command)
    raise Error, "#{command.first} failed: #{output.first(500)}" unless status.success?
  end
end
