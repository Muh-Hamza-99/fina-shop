module Whatsapp
  # Handles a Cloud API webhook payload for one store: records each inbound message (once, by
  # wa_message_id) and turns quote reply buttons ("accept:<token>", …) into quote transitions.
  # Used by the real webhook and by the admin simulator, so the demo exercises the real path.
  class InboundProcessor
    ACTIONS = { "accept" => :accept, "reject" => :reject, "revise" => :request_revision }.freeze

    def self.call(store:, payload:) = new(store).call(payload)

    def initialize(store)
      @store = store
    end

    def call(payload)
      Array(payload["entry"]).flat_map { |entry| Array(entry["changes"]) }
        .flat_map { |change| Array(change.dig("value", "messages")) }
        .each { |message| process(message) }
    end

    private
      def process(message)
        return if WhatsappMessage.exists?(wa_message_id: message["id"])

        phone = "+#{message["from"]}"
        reply_id, text = extract(message)
        quote_request = quote_for(reply_id, phone)
        record = @store.whatsapp_messages.create!(wa_message_id: message["id"], direction: "inbound", phone: phone,
          quote_request: quote_request, delivery_status: "received", message_kind: reply_id ? "button" : "text",
          body: text, raw_payload: message)
        Broadcaster.changed(record)

        act_on(reply_id, quote_request, phone) if quote_request
      rescue ActiveRecord::RecordNotUnique
        # The same webhook delivered twice at once; the first one wins.
      end

      def extract(message)
        case message["type"]
        when "interactive" then message.dig("interactive", "button_reply").values_at("id", "title")
        when "button" then message.dig("button").values_at("payload", "text")
        else [ nil, message.dig("text", "body") ]
        end
      end

      # Only the quote's own customer can answer it.
      def quote_for(reply_id, phone)
        return unless reply_id&.include?(":")

        _action, token = reply_id.split(":", 2)
        quote_request = @store.quote_requests.find_by(public_token: token)
        quote_request if quote_request&.customer&.phone == phone
      end

      def act_on(reply_id, quote_request, phone)
        action = ACTIONS[reply_id.split(":").first]
        return unless action

        Quotes::TransitionService.call(quote_request, action, actor: "whatsapp", note: (I18n.t("whatsapp.via_whatsapp", locale: :en) if action == :request_revision))
        reply(phone, quote_request, I18n.t("whatsapp.replies.#{action}", locale: :ar, reference: quote_request.reference_code) + "\n" +
                                    I18n.t("whatsapp.replies.#{action}", locale: :en, reference: quote_request.reference_code))
      rescue Quotes::InvalidTransition
        reply(phone, quote_request, I18n.t("whatsapp.replies.unavailable", locale: :ar) + "\n" + I18n.t("whatsapp.replies.unavailable", locale: :en))
      end

      def reply(phone, quote_request, text)
        record = @store.whatsapp_messages.create!(direction: "outbound", phone: phone, quote_request: quote_request, message_kind: "text",
          body: text, raw_payload: { messaging_product: "whatsapp", to: phone.delete("+"), type: "text", text: { body: text } })
        Whatsapp.channel.deliver(record)
        Broadcaster.changed(record)
      end
  end
end
