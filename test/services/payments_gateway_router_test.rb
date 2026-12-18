require "test_helper"

class Payments::GatewayRouterTest < ActiveSupport::TestCase
  test "uses the demo adapter for every online rail until credentials are configured" do
    Payments::GatewayRouter::ONLINE_METHODS.each do |method|
      assert_instance_of Payments::DemoAdapter, Payments::GatewayRouter.adapter_for(method), method
    end
  end

  test "offline methods aren't routed to a gateway" do
    assert_raises(ArgumentError) { Payments::GatewayRouter.adapter_for("bank_transfer") }
  end

  test "only allows checkout redirects to our own paths or known provider hosts" do
    assert Payments::GatewayRouter.safe_checkout_url?("/pay/demo/demo_123")
    assert Payments::GatewayRouter.safe_checkout_url?("https://checkout.tabby.ai/session/1")
    assert_not Payments::GatewayRouter.safe_checkout_url?("https://evil.example/pay")
    assert_not Payments::GatewayRouter.safe_checkout_url?("//evil.example/pay")
  end
end
