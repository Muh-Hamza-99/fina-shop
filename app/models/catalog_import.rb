# A batch of products being imported (spreadsheet, or AI-extracted from a URL or text), reviewed
# row by row before publishing.
class CatalogImport < ApplicationRecord
  belongs_to :store
  belongs_to :user, optional: true
  has_many :rows, -> { order(:position, :id) }, class_name: "CatalogImportRow", inverse_of: :catalog_import, dependent: :delete_all
  has_one_attached :file

  enum :status, %w[pending processing review completed failed].index_by(&:itself), validate: true
  enum :source_kind, %w[file url text].index_by(&:itself), validate: true, prefix: :source

  validates :file, presence: true, if: :source_file?
  validates :source_text, presence: true, unless: :source_file?
end
