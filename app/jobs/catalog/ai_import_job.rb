module Catalog
  # Extracts review rows from a web page or pasted text with AI.
  class AiImportJob < ApplicationJob
    queue_as :default

    def perform(catalog_import)
      catalog_import.update!(status: "processing")
      text = catalog_import.source_url? ? PageFetcher.call(catalog_import.source_text) : catalog_import.source_text
      rows = AiExtractor.call(text)
      CatalogImport.transaction do
        rows.each_with_index { |row, position| catalog_import.rows.create!(**row, position: position) }
        catalog_import.update!(status: "review")
      end
    rescue Ai::Error, PageFetcher::Error => error
      catalog_import.update!(status: "failed", error: error.message.first(500))
    ensure
      Turbo::StreamsChannel.broadcast_refresh_to(catalog_import)
    end
  end
end
