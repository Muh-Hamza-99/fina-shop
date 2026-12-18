require "test_helper"

class PosSync::DeliverJobTest < ActiveJob::TestCase
  ENDPOINT = "https://pos.example.sa/fina/events"

  setup do
    @store = stores(:elshohail)
    @store.update!(pos_sync_enabled: true, pos_endpoint_url: ENDPOINT, pos_secret: "pos-secret")
  end

  test "stock changes are sent signed; failures back off, then dead-letter, and can be retried" do
    stub_request(:post, ENDPOINT).to_return(status: 503).then.to_return(status: 503).then.to_return(status: 503)
      .then.to_return(status: 503).then.to_return(status: 503).then.to_return(status: 503).then.to_return(status: 200)

    perform_enqueued_jobs { Inventory::AdjustService.call(product: products(:mixer), set_to: 40, reason: "manual_count") }

    event = @store.pos_sync_events.sole
    assert event.dead?
    assert_equal PosSync::DeliverJob::ATTEMPTS, event.attempts
    assert_requested(:post, ENDPOINT, times: PosSync::DeliverJob::ATTEMPTS) do |request|
      request.headers["X-Fina-Signature"] == PosSync.sign("pos-secret", request.body) && JSON.parse(request.body).dig("data", "sku") == "MX-20"
    end

    event.update!(status: "pending", attempts: 0)
    perform_enqueued_jobs { PosSync::DeliverJob.perform_later(event) }
    assert event.reload.delivered?
  end

  test "stock set by the POS isn't echoed back to it" do
    PosSync::StockUpdate.call(@store, { "items" => [ { "sku" => "mx-20", "quantity" => 12 } ] })
    assert_equal 12, products(:mixer).reload.stock_qty
    assert_equal [ "stock.updated" ], @store.pos_sync_events.pluck(:event_type)
    assert_enqueued_jobs 0, only: PosSync::DeliverJob
  end
end
