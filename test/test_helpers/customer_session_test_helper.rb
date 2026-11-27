module CustomerSessionTestHelper
  # Signs a buyer in on the current storefront host (integration tests).
  def sign_in_customer(customer)
    cookie_jar = ActionDispatch::TestRequest.create.cookie_jar
    cookie_jar.signed[:customer_id] = customer.id
    cookies[:customer_id] = cookie_jar[:customer_id]
  end
end

ActiveSupport.on_load(:action_dispatch_integration_test) do
  include CustomerSessionTestHelper
end
