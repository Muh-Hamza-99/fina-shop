require "test_helper"

class Whatsapp::NotifyQuoteJobTest < ActiveJob::TestCase
  setup do
    @quote = quote_requests(:nakhla_mixers)
    item = quote_items(:nakhla_mixer)
    @send = -> { Quotes::SendQuoteService.call(quote_request: @quote, user: users(:elshohail_owner), params: { items: { item.id.to_s => { quantity: "6", unit_price: "4,200" } } }) }
  end

  test "sending a quote queues the WhatsApp notification" do
    assert_enqueued_with(job: Whatsapp::NotifyQuoteJob, args: [ @quote ]) { @send.call }
  end

  test "the buyer gets an interactive message with accept, reject and revise buttons" do
    @send.call
    Whatsapp::NotifyQuoteJob.perform_now(@quote)

    message = @quote.whatsapp_messages.sole
    assert message.outbound?
    assert message.kind_interactive?
    assert message.delivery_sent?
    assert_match(/\Awamid\.demo\./, message.wa_message_id)
    assert_equal "+966551112222", message.phone
    assert_equal %W[accept:#{@quote.public_token} reject:#{@quote.public_token} revise:#{@quote.public_token}], message.buttons.map(&:first)
    assert_includes message.body, @quote.reference_code
  end
end
