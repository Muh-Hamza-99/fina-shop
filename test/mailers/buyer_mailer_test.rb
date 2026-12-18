require "test_helper"

class BuyerMailerTest < ActionMailer::TestCase
  setup do
    @quote = quote_requests(:nakhla_mixers)
    @quote.customer.update!(email: "fahad@nakhla.example")
    quote_items(:nakhla_mixer).update!(quoted_qty: 6, quoted_unit_price_halalas: 420_000, line_total_halalas: 2_520_000)
    Quotes::TransitionService.call(@quote, :quote, actor: "merchant")
  end

  test "quotation email links to the quote and attaches its PDF" do
    mail = BuyerMailer.with(quote_request: @quote).quote_ready

    assert_equal [ "fahad@nakhla.example" ], mail.to
    assert_equal [ stores(:elshohail).email ], mail.reply_to
    assert_includes mail.subject, @quote.reference_code
    assert_includes mail.text_part.body.to_s, "elshohail.example.com/quotes/#{@quote.public_token}"
    assert_equal "#{@quote.reference_code}.pdf", mail.attachments.first.filename
  end

  test "paid orders email the tax invoice" do
    Quotes::TransitionService.call(@quote, :accept, actor: "buyer")
    order = @quote.reload.order
    order.update!(status: "paid", paid_at: Time.current)

    assert_enqueued_email_with BuyerMailer.with(order: order), :order_receipt do
      Whatsapp::NotifyPaymentJob.perform_now(order)
    end
    mail = BuyerMailer.with(order: order).order_receipt
    assert_includes mail.subject, order.number
    assert_equal "#{order.number}.pdf", mail.attachments.first.filename
  end
end
