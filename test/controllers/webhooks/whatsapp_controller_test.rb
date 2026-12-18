require "test_helper"

class Webhooks::WhatsappControllerTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper

  SECRETS = { "WHATSAPP_APP_SECRET" => "app-secret", "WHATSAPP_VERIFY_TOKEN" => "verify-me" }.freeze

  setup do
    @store = stores(:elshohail)
    @store.update!(whatsapp_phone_number_id: "1098765")
    @quote = quote_requests(:nakhla_mixers)
    quote_items(:nakhla_mixer).update!(quoted_qty: 6, quoted_unit_price_halalas: 420_000, line_total_halalas: 2_520_000)
    Quotes::TransitionService.call(@quote, :quote, actor: "merchant")
  end

  test "answers Meta's verification handshake only with the right token" do
    with_env(SECRETS) do
      get "/webhooks/whatsapp", params: { "hub.mode" => "subscribe", "hub.verify_token" => "verify-me", "hub.challenge" => "42" }
      assert_equal "42", response.body
      get "/webhooks/whatsapp", params: { "hub.mode" => "subscribe", "hub.verify_token" => "wrong", "hub.challenge" => "42" }
      assert_response :forbidden
    end
  end

  test "signed button replies accept the quote once; unsigned or tampered posts are rejected" do
    body = payload(message: { "from" => "966551112222", "id" => "wamid.in.1", "type" => "interactive",
      "interactive" => { "type" => "button_reply", "button_reply" => { "id" => "accept:#{@quote.public_token}", "title" => "Accept" } } }).to_json

    with_env(SECRETS) do
      post "/webhooks/whatsapp", params: body, headers: { "Content-Type" => "application/json", "X-Hub-Signature-256" => "sha256=forged" }
      assert_response :unauthorized

      perform_enqueued_jobs do
        2.times { post "/webhooks/whatsapp", params: body, headers: signed(body) }
      end
    end

    assert_response :ok
    assert @quote.reload.accepted?
    assert_equal 1, WebhookEvent.where(provider: "whatsapp").count
    assert_equal 1, @store.whatsapp_messages.where(wa_message_id: "wamid.in.1").count
  end

  test "delivery statuses update outbound messages" do
    message = @store.whatsapp_messages.create!(direction: "outbound", phone: "+966551112222", wa_message_id: "wamid.out.1", delivery_status: "sent")
    body = payload(status: { "id" => "wamid.out.1", "status" => "read" }).to_json
    with_env(SECRETS) { perform_enqueued_jobs { post "/webhooks/whatsapp", params: body, headers: signed(body) } }
    assert_equal "read", message.reload.delivery_status
  end

  private
    def payload(message: nil, status: nil)
      value = { "messaging_product" => "whatsapp", "metadata" => { "phone_number_id" => "1098765" } }
      value["messages"] = [ message ] if message
      value["statuses"] = [ status ] if status
      { "object" => "whatsapp_business_account", "entry" => [ { "id" => "waba", "changes" => [ { "field" => "messages", "value" => value } ] } ] }
    end

    def signed(body)
      { "Content-Type" => "application/json", "X-Hub-Signature-256" => "sha256=#{OpenSSL::HMAC.hexdigest("SHA256", "app-secret", body)}" }
    end
end
