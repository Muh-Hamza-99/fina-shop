require "test_helper"

class MoyasarCheckoutTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper

  INVOICES = "https://api.moyasar.com/v1/invoices"
  SETTINGS = { "MOYASAR_SECRET_KEY" => "sk_test_x", "MOYASAR_WEBHOOK_SECRET" => "hook-secret" }.freeze

  setup do
    host! Hosts.store_host(stores(:elshohail))
    @quote = quote_requests(:nakhla_mixers)
    item = quote_items(:nakhla_mixer)
    Quotes::SendQuoteService.call(quote_request: @quote, user: users(:elshohail_owner), params: { items: { item.id.to_s => { quantity: "6", unit_price: "4,200" } } })
    Quotes::TransitionService.call(@quote, :accept, actor: "buyer")
    @order = @quote.reload.order
  end

  test "mada through a Moyasar invoice: 3-D Secure return is verified with the API" do
    stub_request(:post, INVOICES).with(basic_auth: [ "sk_test_x", "" ])
      .to_return(status: 201, body: { id: "inv_1", url: "https://checkout.moyasar.com/invoices/inv_1", status: "initiated" }.to_json)

    with_env(SETTINGS) do
      post storefront_quote_checkout_path(@quote.public_token), params: { method_type: "mada" }
      assert_redirected_to "https://checkout.moyasar.com/invoices/inv_1"
      transaction = @order.payment_transactions.sole
      assert_requested(:post, INVOICES) { |request| JSON.parse(request.body)["amount"] == @order.total_halalas }

      stub_invoice(status: "paid", amount: @order.total_halalas)
      get storefront_payment_return_path(transaction.idempotency_key, id: "pay_1", status: "paid") # query params are ignored
      assert_redirected_to storefront_quote_path(@quote.public_token)
      assert @order.reload.paid?
    end
  end

  test "webhooks need the shared secret, and a wrong amount never marks the order paid" do
    transaction = @order.payment_transactions.create!(store: stores(:elshohail), provider: "moyasar", method_type: "apple_pay",
      amount_halalas: @order.total_halalas, external_id: "inv_2", status: "requires_action")
    stub_invoice(id: "inv_2", status: "paid", amount: @order.total_halalas - 100)
    body = { id: "evt_1", type: "payment_paid", data: { id: "pay_2", invoice_id: "inv_2", status: "paid" } }

    with_env(SETTINGS) do
      post payments_webhook_path("moyasar"), params: body.merge(secret_token: "guess").to_json, headers: { "Content-Type" => "application/json" }
      assert_response :unauthorized

      perform_enqueued_jobs do
        post payments_webhook_path("moyasar"), params: body.merge(secret_token: "hook-secret").to_json, headers: { "Content-Type" => "application/json" }
      end
    end

    assert_response :ok
    assert transaction.reload.failed?
    assert_equal "amount_mismatch", transaction.metadata["error"]
    assert_not @order.reload.paid?
  end

  private
    def stub_invoice(status:, amount:, id: "inv_1")
      stub_request(:get, "#{INVOICES}/#{id}").to_return(status: 200, body: { id: id, status: status, amount: amount, currency: "SAR" }.to_json)
    end
end
