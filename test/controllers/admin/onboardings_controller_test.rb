require "test_helper"

class Admin::OnboardingsControllerTest < ActionDispatch::IntegrationTest
  setup do
    host! Hosts.admin_host
    sign_in_as users(:bare_owner)
    @store = stores(:bare)
  end

  test "walks through the three steps and marks the store onboarded" do
    patch admin_onboarding_path(step: "business"), params: { store: { name_ar: "متجر", vat_number: "300000000000033", city: "جدة" } }
    assert_redirected_to admin_onboarding_path(step: "catalog")
    assert_equal "300000000000033", @store.reload.vat_number

    patch admin_onboarding_path(step: "catalog")
    assert_redirected_to admin_onboarding_path(step: "channels")

    patch admin_onboarding_path(step: "channels"), params: { store: { whatsapp_phone: "0551230000", show_prices_default: "0" } }
    assert_redirected_to admin_root_path
    assert @store.reload.onboarded?
    assert_equal [ "+966551230000", false ], [ @store.whatsapp_phone, @store.show_prices_default ]
  end

  test "invalid details re-render the step" do
    patch admin_onboarding_path(step: "business"), params: { store: { vat_number: "123" } }
    assert_response :unprocessable_entity
    assert_select "#vat_number_error"
  end
end
