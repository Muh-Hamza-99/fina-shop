module Whatsapp
  # Pretends to send: marks the message sent with a fake id. The admin WhatsApp simulator shows it.
  class DemoChannel
    def deliver(message)
      message.update!(wa_message_id: "wamid.demo.#{SecureRandom.hex(12)}", delivery_status: "sent")
    end
  end
end
