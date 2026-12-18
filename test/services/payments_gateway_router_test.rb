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
end
