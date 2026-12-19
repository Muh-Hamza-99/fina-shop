# Meta WhatsApp Cloud API webhook (on any host). GET answers Meta's verification handshake; POST is
# accepted only with a valid X-Hub-Signature-256 (HMAC-SHA256 of the raw body with the app secret),
# stored once and processed in the background.
class Webhooks::WhatsappController < ActionController::API
  rate_limit to: 600, within: 1.minute, only: :create, with: -> { head :too_many_requests }
  def verify
    if params["hub.mode"] == "subscribe" && secure_equal?(params["hub.verify_token"], Whatsapp.setting(:verify_token))
      render plain: params["hub.challenge"]
    else
      head :forbidden
    end
  end

  def create
    body = request.raw_post
    return head :unauthorized unless valid_signature?(body)

    event = WebhookEvent.record(provider: "whatsapp", external_id: Digest::SHA256.hexdigest(body), payload: JSON.parse(body))
    Whatsapp::WebhookProcessorJob.perform_later(event) if event
    head :ok
  rescue JSON::ParserError
    head :bad_request
  end

  private
    def valid_signature?(body)
      secret = Whatsapp.setting(:app_secret)
      return false if secret.blank?

      expected = "sha256=#{OpenSSL::HMAC.hexdigest("SHA256", secret, body)}"
      secure_equal?(request.headers["X-Hub-Signature-256"], expected)
    end

    def secure_equal?(given, expected)
      given.present? && expected.present? && ActiveSupport::SecurityUtils.secure_compare(given.to_s, expected.to_s)
    end
end
