require "test_helper"

class CustomerSignInTest < ActionDispatch::IntegrationTest
  setup do
    Otp::TestDeliverer.deliveries.clear
    host! Hosts.store_host(stores(:elshohail))
  end

  test "signs in with a phone code and returns to the cart" do
    get storefront_account_path
    assert_redirected_to new_storefront_session_path(return_to: storefront_account_path)

    get new_storefront_session_path(return_to: storefront_cart_path)
    post storefront_session_path, params: { phone: "0559998888" }
    assert_redirected_to new_storefront_session_code_path

    post storefront_session_code_path, params: { code: "000000" }
    assert_response :unprocessable_entity

    post storefront_session_code_path, params: { code: Otp::TestDeliverer.last_code }
    assert_redirected_to storefront_cart_path

    get storefront_account_path
    assert_response :success
    assert_select "bdi", "+966559998888"

    delete storefront_session_path
    get storefront_account_path
    assert_response :redirect
  end

  test "return_to can't send buyers to another site" do
    get new_storefront_session_path(return_to: "//evil.example")
    post storefront_session_path, params: { phone: "0559998888" }
    post storefront_session_code_path, params: { code: Otp::TestDeliverer.last_code }
    assert_redirected_to storefront_account_path
  end

  test "a customer cookie from one store doesn't sign in on another" do
    host! Hosts.store_host(stores(:bare))
    cookie_jar = ActionDispatch::TestRequest.create.cookie_jar
    cookie_jar.signed[:customer_id] = customers(:nakhla).id # an elshohail customer
    cookies[:customer_id] = cookie_jar[:customer_id]

    get storefront_account_path
    assert_response :redirect
  end
end
