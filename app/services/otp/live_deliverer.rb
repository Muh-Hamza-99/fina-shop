module Otp
  # Production delivery: WhatsApp first (what Saudi buyers use), SMS if WhatsApp can't send.
  class LiveDeliverer
    class Undeliverable < StandardError; end

    def deliver(store:, phone:, code:)
      [ WhatsappDeliverer, SmsDeliverer ].each do |deliverer|
        return true if deliverer.new.deliver(store: store, phone: phone, code: code)
      end
      raise Undeliverable, "Couldn't send a sign-in code to #{phone}"
    end
  end
end
