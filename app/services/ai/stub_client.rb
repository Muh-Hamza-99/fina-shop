module Ai
  # Returns queued responses so tests never call the API; records each request.
  class StubClient
    def self.responses = @responses ||= []
    def self.requests = @requests ||= []
    def self.reset! = [ responses.clear, requests.clear ]

    def json(system:, prompt:, schema:, effort: "medium")
      self.class.requests << { system: system, prompt: prompt, schema: schema }
      response = self.class.responses.shift or raise Error, "No stubbed AI response"
      response.is_a?(Exception) ? raise(response) : response.deep_stringify_keys
    end
  end
end
