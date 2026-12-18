module Whatsapp
  # A Cloud API template message (pre-approved in Meta Business Manager, Arabic): used to reach buyers
  # outside the 24-hour window. Templates: quote_ready(store, reference, total, link),
  # payment_received(store, order number, total, link).
  module Template
    def self.payload(phone, name, *parameters)
      {
        "messaging_product" => "whatsapp", "to" => phone.delete("+"), "type" => "template",
        "template" => {
          "name" => name, "language" => { "code" => "ar" },
          "components" => [ { "type" => "body", "parameters" => parameters.map { |text| { "type" => "text", "text" => text.to_s } } } ]
        }
      }
    end
  end
end
