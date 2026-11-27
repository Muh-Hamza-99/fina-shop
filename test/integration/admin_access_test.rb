require "test_helper"

class AdminAccessTest < ActionDispatch::IntegrationTest
  test "every admin section requires sign in" do
    host! Hosts.admin_host
    [ admin_root_path, admin_products_path, admin_categories_path, admin_quote_requests_path, admin_customers_path,
      admin_analytics_path, admin_theme_path, admin_store_settings_path, admin_billing_path ].each do |path|
      get path
      assert_redirected_to new_admin_session_path, "#{path} should require sign in"
    end
  end

  test "store comes from the signed-in user, not the host or params" do
    host! Hosts.admin_host
    sign_in_as users(:bare_owner)

    get admin_root_path, params: { store_id: stores(:elshohail).id, subdomain: "elshohail" }
    assert_select "#current_store", stores(:bare).name_ar
  end

  test "admin sign in and signup only exist on the admin host" do
    host! Hosts.apex_host
    %w[/session/new /signup].each do |path|
      get path
      assert_response :not_found, "#{path} on the apex"
    end

    # On storefronts /session is the buyer's phone sign-in, never the merchant login.
    host! Hosts.store_host(stores(:elshohail))
    get "/signup"
    assert_response :not_found
    get "/session/new"
    assert_select "input[type=password]", count: 0
    post "/session", params: { email_address: users(:elshohail_owner).email_address, password: "password" }
    assert_nil cookies[:session_id]
  end
end
