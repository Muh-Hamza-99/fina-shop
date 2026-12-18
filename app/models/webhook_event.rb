# A provider webhook as received. external_id dedupes redeliveries.
class WebhookEvent < ApplicationRecord
  validates :provider, :external_id, presence: true

  # Records the event unless it was seen before. Returns the new event, or nil for a duplicate.
  def self.record(provider:, external_id:, payload:)
    transaction(requires_new: true) { create!(provider: provider, external_id: external_id, payload: payload) }
  rescue ActiveRecord::RecordNotUnique
    nil
  end
end
