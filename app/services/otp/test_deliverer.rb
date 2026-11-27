module Otp
  # Keeps sent codes in memory so tests can read them.
  class TestDeliverer
    Delivery = Data.define(:store, :phone, :code)

    def self.deliveries = @deliveries ||= []
    def self.last_code = deliveries.last&.code

    def deliver(store:, phone:, code:)
      self.class.deliveries << Delivery.new(store: store, phone: phone, code: code)
    end
  end
end
