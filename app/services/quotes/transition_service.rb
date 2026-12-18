# The only way a quote request changes status. Each change runs under a row lock, checks the
# current status, who is acting and (for accept) expiry, stamps timestamps and logs a QuoteEvent.
#
#   Quotes::TransitionService.call(quote, :quote, actor: "merchant", user: Current.user,
#     attributes: { expires_at: 7.days.from_now })
#   Quotes::TransitionService.call(quote, :accept, actor: "buyer")
module Quotes
  class TransitionService
    RULES = {
      view:             { from: %w[submitted],              to: "viewed",             actors: %w[merchant] },
      quote:            { from: %w[submitted viewed revised], to: "quoted",           actors: %w[merchant] },
      request_revision: { from: %w[quoted],                 to: "revised",            actors: %w[buyer whatsapp] },
      accept:           { from: %w[quoted],                 to: "accepted",           actors: %w[buyer whatsapp] },
      reject:           { from: %w[quoted],                 to: "rejected",           actors: %w[buyer whatsapp] },
      expire:           { from: %w[quoted],                 to: "expired",            actors: %w[system] },
      convert:          { from: %w[accepted],               to: "converted_to_order", actors: %w[system] }
    }.freeze

    def self.call(...) = new(...).call

    def initialize(quote_request, event, actor:, user: nil, note: nil, metadata: {}, attributes: {})
      @quote_request, @event, @actor, @user, @note, @metadata, @attributes =
        quote_request, event.to_sym, actor.to_s, user, note.presence, metadata, attributes
      @rule = RULES.fetch(@event) { raise InvalidTransition, "unknown event #{event}" }
    end

    def call
      @quote_request.with_lock do
        check!
        @quote_request.assign_attributes(@attributes)
        @quote_request.status = @rule[:to]
        stamp_times
        @quote_request.save!
        @quote_request.events.create!(actor_type: @actor, user: @user, action: @event.to_s, note: @note, metadata: @metadata)
      end
      @quote_request
    end

    private
      def check!
        status = @quote_request.status
        raise InvalidTransition, "#{@actor} can't #{@event}" unless @rule[:actors].include?(@actor)
        raise InvalidTransition, "can't #{@event} a #{status} quote" unless @rule[:from].include?(status)
        raise InvalidTransition, "quote expired" if @event == :accept && @quote_request.expires_at&.past?
      end

      def stamp_times
        now = Time.current
        @quote_request.quoted_at = now if @event == :quote
        @quote_request.responded_at = now if %i[accept reject request_revision].include?(@event)
        @quote_request.rejection_reason = @note if @event == :reject
      end
  end
end
