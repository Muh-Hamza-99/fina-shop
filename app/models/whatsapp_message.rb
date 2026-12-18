# A WhatsApp message to or from a buyer. raw_payload keeps the Cloud API JSON as sent or received.
class WhatsappMessage < ApplicationRecord
  belongs_to :store
  belongs_to :quote_request, optional: true

  enum :direction, %w[outbound inbound].index_by(&:itself), validate: true
  enum :delivery_status, %w[queued sent delivered read failed received].index_by(&:itself), validate: true, prefix: :delivery
  enum :message_kind, %w[text interactive template button].index_by(&:itself), validate: true, prefix: :kind

  validates :phone, presence: true

  # Reply buttons for interactive messages, as [[id, title], ...].
  def buttons
    raw_payload.dig("interactive", "action", "buttons").to_a.map { |button| button["reply"].values_at("id", "title") }
  end
end
