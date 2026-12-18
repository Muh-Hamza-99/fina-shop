require "net/http"

module Otp
  # Sends the code by SMS through Unifonic (Saudi sender IDs). Settings: credentials
  # unifonic.{app_sid,sender_id} or UNIFONIC_APP_SID / UNIFONIC_SENDER_ID.
  class SmsDeliverer
    URL = "https://el.cloud.unifonic.com/rest/SMS/messages"

    def deliver(store:, phone:, code:)
      app_sid = setting(:app_sid)
      return false if app_sid.blank?

      body = I18n.t("otp.sms", locale: :ar, code: code, store: store.name(:ar))
      response = Net::HTTP.post_form(URI(URL), "AppSid" => app_sid, "SenderID" => setting(:sender_id).to_s,
        "Recipient" => phone.delete("+"), "Body" => body)
      return true if response.is_a?(Net::HTTPSuccess) && JSON.parse(response.body)["success"].to_s == "true"

      Rails.logger.error("SMS send failed (#{response.code}): #{response.body.to_s.first(300)}")
      false
    rescue SocketError, Timeout::Error, SystemCallError, OpenSSL::SSL::SSLError, JSON::ParserError => error
      Rails.logger.error("SMS send failed: #{error.message}")
      false
    end

    private
      def setting(name) = Rails.application.credentials.dig(:unifonic, name) || ENV["UNIFONIC_#{name.to_s.upcase}"]
  end
end
