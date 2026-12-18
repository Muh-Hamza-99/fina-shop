# Tells open pages that a quote request changed. Pages re-fetch themselves (Turbo 8 page
# refresh), so each viewer re-renders in their own locale and with their own permissions.
module Quotes
  class Broadcaster
    def self.changed(quote_request)
      Turbo::StreamsChannel.broadcast_refresh_to(quote_request.store, :quote_requests) # merchant inbox + request pages
      Turbo::StreamsChannel.broadcast_refresh_to(quote_request)                       # buyer's quotation + request pages
    end
  end
end
