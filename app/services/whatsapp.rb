# WhatsApp messaging. The channel that actually sends is set per environment
# (config.x.whatsapp_channel): Whatsapp::DemoChannel until the Cloud API is configured.
module Whatsapp
  def self.channel
    Rails.configuration.x.whatsapp_channel.constantize.new
  end
end
