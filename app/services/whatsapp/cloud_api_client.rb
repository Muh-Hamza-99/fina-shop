module Whatsapp
  # Sends through Meta's WhatsApp Cloud API from the store's phone number. Outside the 24-hour
  # customer service window (no message from the buyer in the last 24h) only an approved template
  # may be sent, so messages carry a template fallback in raw_payload["fallback_template"].
  class CloudApiClient
    WINDOW = 24.hours

    def deliver(message)
      store = message.store
      return DemoChannel.new.deliver(message) if store.whatsapp_phone_number_id.blank?

      payload = payload_for(message)
      id = GraphApi.send_message(store.whatsapp_phone_number_id, payload) if payload
      message.update!(wa_message_id: id, delivery_status: id ? "sent" : "failed")
    end

    private
      def payload_for(message)
        payload = message.raw_payload.except("fallback_template")
        window_open?(message) ? payload : message.raw_payload["fallback_template"]
      end

      def window_open?(message)
        message.store.whatsapp_messages.where(direction: "inbound", phone: message.phone, created_at: WINDOW.ago..).exists?
      end
  end
end
