require "test_helper"

class StoreThemeTest < ActiveSupport::TestCase
  test "theme settings merge into theme_config and are validated" do
    store = stores(:elshohail)
    store.theme = { accent_color: "#ffcc00", hero_title_en: "  Bulk kitchen gear  " }
    assert store.save
    assert_equal({ "template" => "classic", "accent_color" => "#ffcc00", "brand_color" => "#5B5FEF", "hero_title_en" => "Bulk kitchen gear" },
      store.reload.theme_config)
    assert_equal "Bulk kitchen gear", store.theme.hero_title(:ar) # falls back to the other language

    store.theme = { accent_color: "red; background: url(x)", template: "nope" }
    assert_not store.valid?
    assert store.errors.of_kind?(:theme_accent_color, :invalid)
    assert store.errors.of_kind?(:theme_template, :inclusion)
  end
end
