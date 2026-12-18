# Tells open pages that a quote request changed. Pages re-fetch themselves (Turbo 8 page
# refresh), so each viewer re-renders in their own locale and with their own permissions.
module Quotes
  class Broadcaster
    # Waits for any open transaction to commit, so refreshed pages never read stale data.
    def self.changed(quote_request)
      ActiveRecord.after_all_transactions_commit do
        Turbo::StreamsChannel.broadcast_refresh_to(quote_request.store, :quote_requests) # merchant inbox + request pages
        Turbo::StreamsChannel.broadcast_refresh_to(quote_request)                       # buyer's quotation + request pages
      end
    end
  end
end
