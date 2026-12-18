require "test_helper"

class Whatsapp::CloudApiClientTest < ActiveSupport::TestCase
  GRAPH = "https://graph.facebook.com/v21.0/1098765/messages"

  setup do
    @store = stores(:elshohail)
    @store.update!(whatsapp_phone_number_id: "1098765")
    @quote = quote_requests(:nakhla_mixers)
    @quote.update_columns(status: "quoted")
    @message = @store.whatsapp_messages.create!(quote_request: @quote, direction: "outbound", phone: "+966551112222",
      message_kind: "interactive", raw_payload: Whatsapp::QuoteMessage.new(@quote).payload)
    stub_request(:post, GRAPH)
      .to_return(status: 200, body: { messages: [ { id: "wamid.sent.1" } ] }.to_json)
  end

  test "outside the 24-hour window the approved template is sent" do
    Whatsapp::CloudApiClient.new.deliver(@message)

    assert_requested(:post, GRAPH) { |request| JSON.parse(request.body).dig("template", "name") == "quote_ready" }
    assert_equal [ "wamid.sent.1", "sent" ], @message.reload.values_at(:wa_message_id, :delivery_status)
  end

  test "inside the window the interactive message with reply buttons is sent" do
    @store.whatsapp_messages.create!(direction: "inbound", phone: "+966551112222", body: "Hi", delivery_status: "received")
    Whatsapp::CloudApiClient.new.deliver(@message)

    assert_requested(:post, GRAPH) do |request|
      payload = JSON.parse(request.body)
      payload["type"] == "interactive" && !payload.key?("fallback_template")
    end
  end
end
