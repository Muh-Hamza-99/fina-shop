module Whatsapp
  # Confirms a paid order to the buyer on WhatsApp, with the receipt link.
  class NotifyPaymentJob < ApplicationJob
    queue_as :default

    def perform(order)
      return unless order.paid? && (quote_request = order.quote_request)

      store = order.store
      link = Rails.application.routes.url_helpers.storefront_quote_receipt_url(quote_request.public_token, host: Hosts.store_host(store))
      body = [ I18n.t("whatsapp.payment_received", locale: :ar, number: order.number, total: Halalas.format(order.total_halalas, locale: :ar)),
               I18n.t("whatsapp.payment_received", locale: :en, number: order.number, total: Halalas.format(order.total_halalas, locale: :en)),
               "", link ].join("\n")
      record = store.whatsapp_messages.create!(quote_request: quote_request, direction: "outbound", phone: order.customer.phone,
        message_kind: "text", body: body, raw_payload: { messaging_product: "whatsapp", to: order.customer.phone.delete("+"), type: "text", text: { body: body },
          fallback_template: Template.payload(order.customer.phone, "payment_received", store.name(:ar), order.number,
            Halalas.format(order.total_halalas, locale: :ar), link) })
      Whatsapp.channel.deliver(record)
      Whatsapp::Broadcaster.changed(record)
      BuyerMailer.with(order: order).order_receipt.deliver_later if order.customer.email.present?
    end
  end
end
