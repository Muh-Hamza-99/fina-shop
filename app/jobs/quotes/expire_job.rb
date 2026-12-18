module Quotes
  # Expires quotations past their validity date (scheduled in config/recurring.yml).
  class ExpireJob < ApplicationJob
    queue_as :default

    def perform
      QuoteRequest.quoted.where(expires_at: ...Time.current).find_each do |quote_request|
        TransitionService.call(quote_request, :expire, actor: "system")
      rescue InvalidTransition
        # Answered by the buyer since we loaded it; nothing to expire.
      end
    end
  end
end
