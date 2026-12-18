# WhatsApp messaging. The channel that sends is set per environment (config.x.whatsapp_channel):
# Whatsapp::DemoChannel, or Whatsapp::CloudApiClient once Meta credentials are configured
# (stores without a connected phone number id still use the demo channel).
module Whatsapp
  def self.channel
    Rails.configuration.x.whatsapp_channel.constantize.new
  end

  # Meta app settings: credentials whatsapp.{access_token,app_secret,verify_token} or WHATSAPP_* env vars.
  def self.setting(name)
    Rails.application.credentials.dig(:whatsapp, name) || ENV["WHATSAPP_#{name.to_s.upcase}"]
  end
end
