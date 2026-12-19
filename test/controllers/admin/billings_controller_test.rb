require "test_helper"

class Admin::BillingsControllerTest < ActionDispatch::IntegrationTest
  test "without Stripe configured, choosing a plan activates it (demo billing)" do
    host! Hosts.admin_host
    sign_in_as users(:elshohail_owner)
    get admin_billing_path
    assert_select "#current_plan", text: /Free trial|تجربة مجانية/

    post subscribe_admin_billing_path(plan: "pro")
    assert_redirected_to admin_billing_url(subscribed: "pro")
    store = stores(:elshohail).reload
    assert store.active?
    assert_equal "pro", store.plan.key
  end
end
