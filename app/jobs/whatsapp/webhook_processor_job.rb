module Whatsapp
  # Applies a stored Cloud API webhook: inbound messages go to the store that owns the receiving
  # phone number (InboundProcessor), delivery statuses update our outbound messages.
  class WebhookProcessorJob < ApplicationJob
    queue_as :default

    STATUSES = %w[sent delivered read failed].freeze

    def perform(event)
      return if event.processed_at

      Array(event.payload["entry"]).flat_map { |entry| Array(entry["changes"]) }.each do |change|
        value = change["value"] || {}
        store = Store.find_by(whatsapp_phone_number_id: value.dig("metadata", "phone_number_id")) or next

        InboundProcessor.call(store: store, payload: { "entry" => [ { "changes" => [ { "value" => value.slice("messages") } ] } ] })
        Array(value["statuses"]).each { |status| update_status(store, status) }
      end
      event.update!(processed_at: Time.current)
    end

    private
      def update_status(store, status)
        return unless status["status"].in?(STATUSES)

        message = store.whatsapp_messages.find_by(wa_message_id: status["id"]) or return
        message.update!(delivery_status: status["status"])
        Broadcaster.changed(message)
      end
  end
end
