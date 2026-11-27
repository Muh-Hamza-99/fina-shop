# Sends sign-in codes. The deliverer is set per environment (config.x.otp_deliverer);
# WhatsApp and SMS deliverers come with the real integrations.
module Otp
  def self.deliverer
    Rails.configuration.x.otp_deliverer.constantize.new
  end
end
