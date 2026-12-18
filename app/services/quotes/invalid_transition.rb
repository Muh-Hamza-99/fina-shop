module Quotes
  # Raised by Quotes::TransitionService for a change the quote's status, actor or expiry doesn't allow.
  class InvalidTransition < StandardError; end
end
