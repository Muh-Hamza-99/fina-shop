module Whatsapp
  # Sends the buyer their quotation on WhatsApp with Accept / Reject / Revise buttons.
  class NotifyQuoteJob < ApplicationJob
    queue_as :default

    def perform(quote_request)
      return unless quote_request.quoted?

      message = QuoteMessage.new(quote_request)
      record = quote_request.store.whatsapp_messages.create!(quote_request: quote_request, direction: "outbound",
        phone: quote_request.customer.phone, message_kind: "interactive", body: message.body, raw_payload: message.payload)
      Whatsapp.channel.deliver(record)
      Whatsapp::Broadcaster.changed(record)
      BuyerMailer.with(quote_request: quote_request).quote_ready.deliver_later if quote_request.customer.email.present?
    end
  end
end
