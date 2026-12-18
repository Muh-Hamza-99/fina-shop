require "test_helper"

class Admin::StoreSettingsControllerTest < ActionDispatch::IntegrationTest
  setup { host! Hosts.admin_host }

  test "e-invoicing can only be activated with the VAT number and national address" do
    sign_in_as users(:bare_owner)
    patch admin_store_settings_path, params: { store: { zatca_enabled: "1" } }
    assert_response :unprocessable_entity
    assert_select "#zatca_enabled_error"
    assert_not stores(:bare).reload.zatca_enabled?
  end

  test "saves store details" do
    sign_in_as users(:elshohail_owner)
    patch admin_store_settings_path, params: { store: { zatca_enabled: "1", name_en: "Elshohail Trading" } }
    assert_redirected_to admin_store_settings_path
    assert_equal [ true, "Elshohail Trading" ], [ stores(:elshohail).reload.zatca_enabled, stores(:elshohail).name_en ]
  end
end
