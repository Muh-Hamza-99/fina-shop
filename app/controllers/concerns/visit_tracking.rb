# Records storefront page views for analytics, skipping bots. Visitors are identified only by a
# salted hash of IP + user agent that changes daily, so nothing personal is stored.
module VisitTracking
  extend ActiveSupport::Concern

  BOT_PATTERN = /bot|crawl|spider|slurp|preview|facebookexternalhit|whatsapp|headless|curl|wget|python|http/i

  private
    def track_visit(product: nil)
      return unless request.get? && response.successful?
      return if theme_preview?
      return if request.user_agent.blank? || request.user_agent.match?(BOT_PATTERN)

      Analytics::RecordVisitJob.perform_later(store_id: Current.store.id, product_id: product&.id, path: request.path,
        visitor_hash: visitor_hash, visited_on: Date.current)
    end

    def visitor_hash
      salt = Rails.application.key_generator.generate_key("visitor-hash-#{Date.current}", 32)
      OpenSSL::HMAC.hexdigest("SHA256", salt, "#{request.remote_ip}|#{request.user_agent}").first(32)
    end
end
