require "test_helper"

class VisitTrackingTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper

  setup { host! Hosts.store_host(stores(:elshohail)) }

  test "product views are recorded without storing IPs, and bots are skipped" do
    perform_enqueued_jobs do
      get storefront_product_path(products(:mixer)), headers: { "User-Agent" => "Mozilla/5.0 (iPhone)" }
    end
    visit = PageVisit.sole
    assert_equal [ stores(:elshohail), products(:mixer), Date.current ], [ visit.store, visit.product, visit.visited_on ]
    assert_no_match(/127\.0\.0\.1/, visit.visitor_hash)

    assert_no_enqueued_jobs(only: Analytics::RecordVisitJob) do
      get storefront_root_path, headers: { "User-Agent" => "Googlebot/2.1" }
    end
  end
end
