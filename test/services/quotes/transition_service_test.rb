require "test_helper"

class Quotes::TransitionServiceTest < ActiveSupport::TestCase
  setup do
    @quote = quote_requests(:nakhla_mixers)
    quote_items(:nakhla_mixer).update!(quoted_qty: 6, quoted_unit_price_halalas: 420_000, line_total_halalas: 2_520_000)
  end

  def transition(event, actor, **options)
    Quotes::TransitionService.call(@quote, event, actor: actor, **options)
  end

  test "follows the negotiation path and logs every step" do
    transition(:view, "merchant", user: users(:elshohail_owner))
    transition(:quote, "merchant", attributes: { expires_at: 7.days.from_now })
    assert @quote.quoted?
    assert @quote.quoted_at.present?

    transition(:request_revision, "buyer", note: "Can you do 4,000?")
    transition(:quote, "merchant")
    transition(:accept, "buyer")

    assert @quote.reload.accepted?
    assert @quote.responded_at.present?
    assert_equal %w[view quote request_revision quote accept], @quote.events.pluck(:action)
  end

  test "can't send a quote with unpriced lines" do
    quote_items(:nakhla_mixer).update!(quoted_unit_price_halalas: nil)
    assert_raises(Quotes::InvalidTransition) { transition(:quote, "merchant") }
  end

  test "rejects transitions that the status or actor doesn't allow" do
    assert_raises(Quotes::InvalidTransition) { transition(:accept, "buyer") }   # not quoted yet
    assert_raises(Quotes::InvalidTransition) { transition(:quote, "buyer") }    # buyers can't quote
    assert @quote.reload.submitted?
    assert_empty @quote.events
  end

  test "can't accept an expired quote, and rejecting records the reason" do
    transition(:quote, "merchant", attributes: { expires_at: 1.day.from_now })
    travel 2.days do
      assert_raises(Quotes::InvalidTransition) { transition(:accept, "buyer") }
    end

    transition(:reject, "buyer", note: "Found a better price")
    assert_equal "Found a better price", @quote.reload.rejection_reason
  end
end
