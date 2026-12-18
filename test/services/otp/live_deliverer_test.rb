require "test_helper"

class Otp::LiveDelivererTest < ActiveSupport::TestCase
  GRAPH = "https://graph.facebook.com/v21.0/1098765/messages"
  UNIFONIC = Otp::SmsDeliverer::URL

  setup do
    @store = stores(:elshohail)
    @store.update!(whatsapp_phone_number_id: "1098765")
  end

  test "sends the WhatsApp authentication template" do
    stub_request(:post, GRAPH).to_return(status: 200, body: { messages: [ { id: "wamid.otp" } ] }.to_json)
    Otp::LiveDeliverer.new.deliver(store: @store, phone: "+966551112222", code: "123456")

    assert_requested(:post, GRAPH) { |request| JSON.parse(request.body).dig("template", "components", 0, "parameters", 0, "text") == "123456" }
    assert_not_requested :post, UNIFONIC
  end

  test "falls back to SMS when WhatsApp fails, and reports when neither can send" do
    stub_request(:post, GRAPH).to_return(status: 400, body: { error: { message: "not on WhatsApp" } }.to_json)
    stub_request(:post, UNIFONIC).to_return(status: 200, body: { success: "true" }.to_json)

    with_env("UNIFONIC_APP_SID" => "sid") do
      Otp::LiveDeliverer.new.deliver(store: @store, phone: "+966551112222", code: "123456")
      assert_requested(:post, UNIFONIC) { |request| URI.decode_www_form(request.body).to_h["Body"].include?("123456") }

      stub_request(:post, UNIFONIC).to_return(status: 500, body: "{}")
      assert_raises(Otp::LiveDeliverer::Undeliverable) do
        Otp::LiveDeliverer.new.deliver(store: @store, phone: "+966551112222", code: "654321")
      end
    end
  end
end
