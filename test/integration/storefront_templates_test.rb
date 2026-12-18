require "test_helper"

class StorefrontTemplatesTest < ActionDispatch::IntegrationTest
  test "the home page renders each template with the store's hero text" do
    store = stores(:elshohail)
    host! Hosts.store_host(store)

    StoreTheme::TEMPLATES.each do |template|
      store.update!(theme: { template: template, hero_title_ar: "معدات المطابخ بالجملة" })
      get storefront_root_path
      assert_response :success
      assert_select "#store_hero[data-template=?] h1", template, text: "معدات المطابخ بالجملة"
      assert_select "#products"
    end
  end
end
