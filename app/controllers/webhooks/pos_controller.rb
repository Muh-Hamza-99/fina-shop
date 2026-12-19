# Stock counts pushed by Fina POS. The store is named in X-Fina-Store and the body is signed with
# that store's POS secret (X-Fina-Signature: sha256=HMAC-SHA256(secret, body)).
class Webhooks::PosController < ActionController::API
  rate_limit to: 300, within: 1.minute, by: -> { request.headers["X-Fina-Store"].to_s.presence || request.remote_ip },
    with: -> { head :too_many_requests }
  def create
    store = Store.find_by(subdomain: request.headers["X-Fina-Store"].to_s, pos_sync_enabled: true)
    body = request.raw_post
    unless store&.pos_secret.present? && ActiveSupport::SecurityUtils.secure_compare(request.headers["X-Fina-Signature"].to_s, PosSync.sign(store.pos_secret, body))
      return head :unauthorized
    end

    updated, unknown = Tenant.with(store) { PosSync::StockUpdate.call(store, JSON.parse(body)) }
    render json: { updated: updated, unknown: unknown }
  rescue JSON::ParserError
    head :bad_request
  end
end
