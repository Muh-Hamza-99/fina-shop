require "test_helper"

class Webhooks::StripeControllerTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper

  setup { @store = stores(:elshohail) }

  test "subscription events move the store through active, past due and canceled, in event order" do
    with_env("STRIPE_WEBHOOK_SECRET" => "whsec_test") do
      deliver "evt_1", "checkout.session.completed", 100, { client_reference_id: @store.id.to_s, customer: "cus_1", subscription: "sub_1", metadata: { plan: "growth" } }
      assert @store.reload.active?
      assert_equal [ "growth", "cus_1" ], @store.subscription.values_at(:plan, :external_customer_id)

      deliver "evt_2", "customer.subscription.updated", 300, subscription("past_due", period_end: 1_900_000_000)
      deliver "evt_3", "customer.subscription.updated", 200, subscription("active") # older, arrives late
      assert @store.reload.past_due?
      assert_equal Time.zone.at(1_900_000_000), @store.subscription.current_period_end

      deliver "evt_4", "customer.subscription.deleted", 400, subscription("canceled")
      deliver "evt_4", "customer.subscription.deleted", 400, subscription("canceled") # Stripe retry
      assert @store.reload.canceled?
      assert_equal "starter", @store.plan.key
      assert_equal 1, WebhookEvent.where(provider: "stripe", external_id: "evt_4").count
    end
  end

  test "unsigned events are rejected" do
    with_env("STRIPE_WEBHOOK_SECRET" => "whsec_test") do
      post stripe_webhook_path, params: { id: "evt_x", type: "customer.subscription.deleted" }.to_json,
        headers: { "Content-Type" => "application/json", "Stripe-Signature" => "t=1,v1=forged" }
    end
    assert_response :bad_request
  end

  private
    def subscription(status, period_end: nil)
      { id: "sub_1", customer: "cus_1", status: status, metadata: { store_id: @store.id.to_s, plan: "growth" },
        items: { data: [ { price: { id: "price_growth" }, current_period_end: period_end }.compact ] } }
    end

    def deliver(id, type, created, object)
      body = { id: id, object: "event", type: type, created: created, data: { object: object } }.to_json
      timestamp = Time.now.to_i
      signature = Stripe::Webhook::Signature.compute_signature(Time.at(timestamp), body, "whsec_test")
      perform_enqueued_jobs do
        post stripe_webhook_path, params: body, headers: { "Content-Type" => "application/json", "Stripe-Signature" => "t=#{timestamp},v1=#{signature}" }
      end
      assert_response :ok
    end
end
