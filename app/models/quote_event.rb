# Append-only history of a quote request: who did what, when.
class QuoteEvent < ApplicationRecord
  ACTOR_TYPES = %w[buyer merchant system whatsapp].freeze

  belongs_to :quote_request, inverse_of: :events
  belongs_to :user, optional: true

  validates :actor_type, inclusion: { in: ACTOR_TYPES }
  validates :action, presence: true

  def readonly? = persisted?
end
