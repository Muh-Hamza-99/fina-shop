module Otp
  # Writes the code to the log. Used in development until WhatsApp/SMS delivery exists.
  class LogDeliverer
    def deliver(store:, phone:, code:)
      Rails.logger.info "[OTP] #{store.subdomain} #{phone}: #{code}"
    end
  end
end
