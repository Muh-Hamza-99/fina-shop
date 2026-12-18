module Otp
  # Sends the code with WhatsApp's authentication template ("otp_code": body {{1}} = code, plus the
  # copy-code button), from the store's number or else the platform number (WHATSAPP_PLATFORM_PHONE_NUMBER_ID).
  class WhatsappDeliverer
    TEMPLATE = "otp_code"

    def deliver(store:, phone:, code:)
      sender = store.whatsapp_phone_number_id.presence || Whatsapp.setting(:platform_phone_number_id)
      return false if sender.blank?

      Whatsapp::GraphApi.send_message(sender, payload(phone, code)).present?
    end

    private
      def payload(phone, code)
        {
          messaging_product: "whatsapp", to: phone.delete("+"), type: "template",
          template: {
            name: TEMPLATE, language: { code: "ar" },
            components: [
              { type: "body", parameters: [ { type: "text", text: code } ] },
              { type: "button", sub_type: "url", index: "0", parameters: [ { type: "text", text: code } ] }
            ]
          }
        }
      end
  end
end
