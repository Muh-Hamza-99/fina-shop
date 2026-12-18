require "test_helper"

class DemoSignInTest < ActionDispatch::IntegrationTest
  test "the landing page links into the demo admin with a short-lived token" do
    host! Hosts.apex_host
    get root_path
    link = css_select("#demo_links a").first["href"]
    assert_match %r{\Ahttp://app\.example\.com/demo/sign_in\?token=}, link

    host! Hosts.admin_host
    get link
    assert_redirected_to admin_root_path
    follow_redirect!
    assert_select "#current_store", stores(:elshohail).name_ar
  end

  test "expired or forged tokens don't sign in" do
    host! Hosts.admin_host
    token = Demo.sign_in_token
    travel Demo::TOKEN_LIFETIME + 1.minute do
      get admin_demo_sign_in_path(token: token)
      assert_redirected_to new_admin_session_path
    end

    forged = Demo.verifier.generate(users(:bare_owner).id, purpose: :demo_sign_in)
    get admin_demo_sign_in_path(token: forged)
    assert_redirected_to new_admin_session_path
  end
end
