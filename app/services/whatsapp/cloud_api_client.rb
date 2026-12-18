require "net/http"

module Whatsapp
  # Sends through Meta's WhatsApp Cloud API from the store's phone number. Outside the 24-hour
  # customer service window (no message from the buyer in the last 24h) only an approved template
  # may be sent, so messages carry a template fallback in raw_payload["fallback_template"].
  class CloudApiClient
    API = "https://graph.facebook.com/v21.0"
    WINDOW = 24.hours

    def deliver(message)
      store = message.store
      return DemoChannel.new.deliver(message) if store.whatsapp_phone_number_id.blank?

      payload = payload_for(message)
      return message.update!(delivery_status: "failed") unless payload

      response = post("#{API}/#{store.whatsapp_phone_number_id}/messages", payload)
      if response.is_a?(Net::HTTPSuccess)
        message.update!(wa_message_id: JSON.parse(response.body).dig("messages", 0, "id"), delivery_status: "sent")
      else
        Rails.logger.error("WhatsApp send failed (#{response.code}): #{response.body.to_s.first(500)}")
        message.update!(delivery_status: "failed")
      end
    end

    private
      def payload_for(message)
        payload = message.raw_payload.except("fallback_template")
        window_open?(message) ? payload : message.raw_payload["fallback_template"]
      end

      def window_open?(message)
        message.store.whatsapp_messages.where(direction: "inbound", phone: message.phone, created_at: WINDOW.ago..).exists?
      end

      def post(url, payload)
        uri = URI(url)
        request = Net::HTTP::Post.new(uri, "Content-Type" => "application/json", "Authorization" => "Bearer #{Whatsapp.setting(:access_token)}")
        request.body = payload.to_json
        Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 5, read_timeout: 15) { |http| http.request(request) }
      end
  end
end
