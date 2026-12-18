require "test_helper"

class Whatsapp::InboundProcessorTest < ActiveSupport::TestCase
  setup do
    @store, @quote = stores(:elshohail), quote_requests(:nakhla_mixers)
    item = quote_items(:nakhla_mixer)
    Quotes::SendQuoteService.call(quote_request: @quote, user: users(:elshohail_owner), params: { items: { item.id.to_s => { quantity: "6", unit_price: "4,200" } } })
  end

  def press(button, phone: "+966551112222")
    payload = Whatsapp::SimulatedWebhook.button_reply(phone: phone, button_id: "#{button}:#{@quote.public_token}", title: button)
    Whatsapp::InboundProcessor.call(store: @store, payload: payload)
    payload
  end

  test "the buyer's Accept button accepts the quote, creates the order and gets a confirmation" do
    press("accept")

    assert @quote.reload.accepted?
    assert @quote.order.present?
    assert_equal "whatsapp", @quote.events.last.actor_type
    inbound, reply = @store.whatsapp_messages.order(:id).last(2)
    assert inbound.inbound?
    assert reply.outbound?
    assert_includes reply.body, @quote.reference_code
  end

  test "the same webhook delivered twice is processed once" do
    payload = press("revise")
    assert_no_difference -> { WhatsappMessage.count } do
      Whatsapp::InboundProcessor.call(store: @store, payload: payload)
    end
    assert @quote.reload.revised?
  end

  test "someone else's number can't answer the quote" do
    press("accept", phone: "+966500000000")
    assert @quote.reload.quoted?
  end
end
