# Calls a language model for structured JSON. The client is set per environment (config.x.ai_client):
# Claude in development/production, a stub with canned responses in tests.
module Ai
  def self.client
    Rails.configuration.x.ai_client.constantize.new
  end
end
