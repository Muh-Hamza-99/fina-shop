module Whatsapp
  # Builds the Cloud API interactive message announcing a quotation, with reply buttons whose ids
  # carry the quote's token: "accept:<token>", "reject:<token>", "revise:<token>".
  class QuoteMessage
    BUTTONS = [ [ "accept", "✅ قبول · Accept" ], [ "reject", "❌ رفض · Reject" ], [ "revise", "✏️ تعديل · Revise" ] ].freeze

    def initialize(quote_request)
      @quote_request = quote_request
    end

    def body
      quote, store = @quote_request, @quote_request.store
      [
        "#{store.name(:ar)}: عرض السعر #{quote.reference_code} جاهز.",
        "الإجمالي: #{Halalas.format(quote.total_halalas, locale: :ar)} شامل الضريبة.",
        "",
        "#{store.name(:en)}: your quotation #{quote.reference_code} is ready.",
        "Total: #{Halalas.format(quote.total_halalas, locale: :en)} incl. VAT.",
        "",
        link
      ].join("\n")
    end

    def payload
      quote, store = @quote_request, @quote_request.store
      interactive.merge(fallback_template: Template.payload(quote.customer.phone, "quote_ready", store.name(:ar), quote.reference_code,
        Halalas.format(quote.total_halalas, locale: :ar), link))
    end

    private
      def link
        Rails.application.routes.url_helpers.storefront_quote_url(@quote_request.public_token, host: Hosts.store_host(@quote_request.store))
      end

      def interactive
        {
          messaging_product: "whatsapp", to: @quote_request.customer.phone.delete("+"), type: "interactive",
          interactive: {
            type: "button",
            body: { text: body },
            action: { buttons: BUTTONS.map { |action, title| { type: "reply", reply: { id: "#{action}:#{@quote_request.public_token}", title: title } } } }
          }
        }
      end
  end
end
