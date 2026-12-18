require "test_helper"

class ReceiptTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper

  setup do
    host! Hosts.store_host(stores(:elshohail))
    @quote = quote_requests(:nakhla_mixers)
    item = quote_items(:nakhla_mixer)
    Quotes::SendQuoteService.call(quote_request: @quote, user: users(:elshohail_owner), params: { items: { item.id.to_s => { quantity: "6", unit_price: "4,200" } } })
    Quotes::TransitionService.call(@quote, :accept, actor: "buyer")
    @order = @quote.reload.order
  end

  def pay
    transaction = @order.payment_transactions.create!(store: @order.store, provider: "demo", method_type: "mada", amount_halalas: @order.total_halalas)
    Payments::SettleOrderService.call(transaction, verdict: { status: "paid", amount_halalas: @order.total_halalas, currency: "SAR", raw: {} })
  end

  test "a paid order has a tax invoice with the ZATCA QR, and the buyer gets it on WhatsApp" do
    assert_enqueued_with(job: Whatsapp::NotifyPaymentJob) { pay }

    get storefront_quote_receipt_path(@quote.public_token)
    assert_response :success
    assert_select "#zatca_qr svg"
    assert_select "#receipt_lines tbody tr", 1
  end

  test "unpaid orders have no receipt" do
    get storefront_quote_receipt_path(@quote.public_token)
    assert_response :not_found
  end
end
