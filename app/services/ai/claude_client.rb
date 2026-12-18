module Ai
  # Claude via the official SDK. Streams (pages can be long) and constrains the reply to a JSON schema.
  # Server-side fallbacks retry a refused request on another model instead of failing the import.
  class ClaudeClient
    def json(system:, prompt:, schema:, effort: "medium")
      stream = client.beta.messages.stream(
        model: Rails.configuration.x.ai_model,
        max_tokens: 64_000,
        system_: system,
        messages: [ { role: "user", content: prompt } ],
        output_config: { effort: effort, format: { type: :json_schema, schema: schema } },
        fallbacks: :default,
        betas: [ "server-side-fallback-2026-07-01" ]
      )
      message = stream.accumulated_message
      raise Error, "The model declined this request" if message.stop_reason == :refusal
      raise Error, "The response was cut off (too much content)" if message.stop_reason == :max_tokens

      JSON.parse(message.content.select { |block| block.type == :text }.map(&:text).join)
    rescue Anthropic::Errors::Error, JSON::ParserError => error
      raise Error, error.message
    end

    private
      def client
        api_key = Rails.application.credentials.dig(:anthropic, :api_key) || ENV["ANTHROPIC_API_KEY"]
        api_key ? Anthropic::Client.new(api_key: api_key) : Anthropic::Client.new
      rescue ArgumentError
        raise Error, "AI isn't configured: set ANTHROPIC_API_KEY or credentials anthropic.api_key"
      end
  end
end
