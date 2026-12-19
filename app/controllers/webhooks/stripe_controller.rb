# Stripe Billing webhooks: verified with the Stripe-Signature header, stored once by event id,
# applied in the background.
class Webhooks::StripeController < ActionController::API
  def create
    event = Stripe::Webhook.construct_event(request.raw_post, request.headers["Stripe-Signature"].to_s, Billing.stripe_webhook_secret.to_s)
    record = WebhookEvent.record(provider: "stripe", external_id: event.id, payload: JSON.parse(request.raw_post))
    Billing::StripeWebhookJob.perform_later(record) if record
    head :ok
  rescue Stripe::SignatureVerificationError, JSON::ParserError
    head :bad_request
  end
end
