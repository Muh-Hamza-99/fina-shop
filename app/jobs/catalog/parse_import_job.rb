module Catalog
  # Reads an uploaded spreadsheet into review rows.
  class ParseImportJob < ApplicationJob
    queue_as :default

    def perform(catalog_import)
      catalog_import.update!(status: "processing")
      rows = catalog_import.file.open { |file| SpreadsheetParser.call(file, catalog_import.file.filename.to_s) }
      CatalogImport.transaction do
        rows.each_with_index { |data, position| catalog_import.rows.create!(data: data, position: position) }
        catalog_import.update!(status: "review")
      end
    rescue CSV::MalformedCSVError, ArgumentError, Zip::Error, Roo::FileNotFound => error
      catalog_import.update!(status: "failed", error: error.message.first(500))
    ensure
      Turbo::StreamsChannel.broadcast_refresh_to(catalog_import)
    end
  end
end
