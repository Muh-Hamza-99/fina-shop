namespace :backups do
  desc "Dump the primary database to backup storage now"
  task dump: :environment do
    puts Backups::DatabaseDumpJob.perform_now
  end

  desc "Restore a backup into a scratch database: bin/rails backups:restore[KEY,DATABASE]"
  task :restore, %i[key database] => :environment do |_, args|
    Backups::Restore.call(key: args.fetch(:key), database: args.fetch(:database))
    puts "Restored #{args[:key]} into #{args[:database]}"
  end
end
