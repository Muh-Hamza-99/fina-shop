module Whatsapp
  # Builds Cloud API webhook payloads for the admin simulator, as Meta would send them.
  module SimulatedWebhook
    module_function

    def button_reply(phone:, button_id:, title:)
      wrap(phone, "type" => "interactive", "interactive" => { "type" => "button_reply", "button_reply" => { "id" => button_id, "title" => title } })
    end

    def text(phone:, body:)
      wrap(phone, "type" => "text", "text" => { "body" => body })
    end

    def wrap(phone, content)
      from = phone.delete("+")
      message = { "from" => from, "id" => "wamid.demo.in.#{SecureRandom.hex(12)}", "timestamp" => Time.current.to_i.to_s }.merge(content)
      { "object" => "whatsapp_business_account",
        "entry" => [ { "id" => "demo", "changes" => [ { "field" => "messages",
          "value" => { "messaging_product" => "whatsapp", "contacts" => [ { "wa_id" => from } ], "messages" => [ message ] } } ] } ] }
    end
  end
end
