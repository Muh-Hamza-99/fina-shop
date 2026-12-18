# Payment provider webhooks. Each provider authenticates its calls its own way; we then store the
# event once and settle in the background by re-reading the payment from the provider.
class Webhooks::PaymentsController < ActionController::API
  PROVIDERS = %w[moyasar].freeze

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
    # Moyasar puts the shared secret in the body.
    def authentic?(provider, payload)
      secret = Payments.setting(provider, :webhook_secret)
      secret.present? && ActiveSupport::SecurityUtils.secure_compare(payload["secret_token"].to_s, secret)
    end

    def event_id(provider, payload) = payload["id"].presence || Digest::SHA256.hexdigest(request.raw_post)
end
