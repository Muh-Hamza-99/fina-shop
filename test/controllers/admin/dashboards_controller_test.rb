require "test_helper"

class Admin::DashboardsControllerTest < ActionDispatch::IntegrationTest
  test "shows KPIs, unquoted requests and recent activity" do
    host! Hosts.admin_host
    sign_in_as users(:elshohail_owner)
    quote = quote_requests(:nakhla_mixers)
    quote.events.create!(actor_type: "buyer", action: "submitted")

    get admin_root_path
    assert_select "#kpi_open_requests", "1"
    assert_select "#priority_actions a[href=?]", admin_quote_request_path(quote)
    assert_select "#activity_feed a[href=?]", admin_quote_request_path(quote)
  end
end
