require "test_helper"

class Admin::CustomersControllerTest < ActionDispatch::IntegrationTest
  test "lists only the signed-in store's customers" do
    host! Hosts.admin_host
    sign_in_as users(:elshohail_owner)

    get admin_customers_path
    assert_select "#customers tbody tr", 1
    assert_select "#customers", text: /Fahad Alharbi/
    assert_select "#customers", text: /Bare Buyer/, count: 0
  end
end
