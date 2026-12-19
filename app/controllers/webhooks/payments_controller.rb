# Payment provider webhooks. Each provider authenticates its calls its own way; we then store the
# event once and settle in the background by re-reading the payment from the provider.
class Webhooks::PaymentsController < ActionController::API
  rate_limit to: 300, within: 1.minute, with: -> { head :too_many_requests }
  PROVIDERS = %w[moyasar tabby fina_pay].freeze

  def create
    provider = params[:provider].presence_in(PROVIDERS) or return head(:not_found)
    payload = JSON.parse(request.raw_post)
    return head :unauthorized unless authentic?(provider, payload)

    event = WebhookEvent.record(provider: provider, external_id: event_id(provider, payload), payload: payload)
    Payments::WebhookJob.perform_later(event) if event
    head :ok
  rescue JSON::ParserError
    head :bad_request
  end

  private
    # Moyasar puts the shared secret in the body; Tabby sends the header we registered with the webhook;
    # Fina Pay signs the body with HMAC-SHA256.
    def authentic?(provider, payload)
      secret = Payments.setting(provider, :webhook_secret)
      return false if secret.blank?

      given, expected = case provider
      when "moyasar" then [ payload["secret_token"], secret ]
      when "tabby" then [ request.headers["X-Tabby-Signature"], secret ]
      when "fina_pay" then [ request.headers["X-Fina-Signature"], "sha256=#{OpenSSL::HMAC.hexdigest("SHA256", secret, request.raw_post)}" ]
      end
      ActiveSupport::SecurityUtils.secure_compare(given.to_s, expected)
    end

    # Moyasar sends an event id; Tabby's body id is the payment's, shared by all its events.
    def event_id(provider, payload)
      (payload["id"].presence if provider.in?(%w[moyasar fina_pay])) || Digest::SHA256.hexdigest(request.raw_post)
    end
end
