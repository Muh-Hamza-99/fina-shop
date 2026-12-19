require "test_helper"

class SecurityHeadersTest < ActionDispatch::IntegrationTest
  test "pages send a strict content security policy, and only the theme preview can be framed by the admin" do
    host! Hosts.store_host(stores(:elshohail))
    get storefront_root_path
    policy = response.headers["Content-Security-Policy"]
    assert_match "script-src 'self' 'nonce-", policy
    assert_match "object-src 'none'", policy
    assert_match "frame-ancestors 'self'", policy

    get storefront_root_path(theme_preview: 1)
    assert_equal "frame-ancestors http://#{Hosts.admin_host}", response.headers["Content-Security-Policy"]
  end
end
