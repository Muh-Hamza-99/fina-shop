require "net/http"

module Whatsapp
  # Minimal Meta Graph API client for sending messages.
  module GraphApi
    BASE = "https://graph.facebook.com/v21.0"

    # Returns the sent message id, or nil (logged) when Meta rejects it.
    def self.send_message(phone_number_id, payload)
      uri = URI("#{BASE}/#{phone_number_id}/messages")
      request = Net::HTTP::Post.new(uri, "Content-Type" => "application/json", "Authorization" => "Bearer #{Whatsapp.setting(:access_token)}")
      request.body = payload.to_json
      response = Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 5, read_timeout: 15) { |http| http.request(request) }
      return JSON.parse(response.body).dig("messages", 0, "id") if response.is_a?(Net::HTTPSuccess)

      Rails.logger.error("WhatsApp send failed (#{response.code}): #{response.body.to_s.first(500)}")
      nil
    rescue SocketError, Timeout::Error, SystemCallError, OpenSSL::SSL::SSLError, JSON::ParserError => error
      Rails.logger.error("WhatsApp send failed: #{error.message}")
      nil
    end
  end
end
