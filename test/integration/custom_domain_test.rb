require "test_helper"

class CustomDomainTest < ActionDispatch::IntegrationTest
  test "a merchant connects a custom domain and the storefront answers on it" do
    host! Hosts.admin_host
    sign_in_as users(:elshohail_owner)
    patch admin_store_settings_path, params: { store: { custom_domain: "https://Shop.Elshohail-Example.com/" } }
    assert_redirected_to admin_store_settings_path
    assert_equal "shop.elshohail-example.com", stores(:elshohail).reload.custom_domain

    get admin_store_settings_path
    assert_select "#custom_domain_settings", text: /stores\.fina\.shop/

    host! "shop.elshohail-example.com"
    get storefront_root_path
    assert_response :success
    assert_select "#store_hero h1", text: stores(:elshohail).name_ar

    host! "unknown-domain.example.org"
    get storefront_root_path
    assert_response :not_found
  end
end
