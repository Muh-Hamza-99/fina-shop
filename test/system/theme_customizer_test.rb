require "application_system_test_case"

class ThemeCustomizerTest < ApplicationSystemTestCase
  test "changing the theme updates the storefront preview live, and saving keeps it" do
    visit_host Hosts.admin_host, "/session/new?locale=en"
    fill_in "Email", with: users(:elshohail_owner).email_address
    fill_in "Password", with: "password"
    click_on "Sign In", class: "btn-primary"
    assert_selector "h1", text: "Dashboard"

    click_on "Customize Theme"
    within_frame("theme_preview") { assert_selector "#store_hero" }
    fill_in "Headline (English)", with: "Kitchen gear in bulk"
    execute_script(<<~JS)
      const input = document.getElementById("store_theme_accent_color")
      input.value = "#ffcc00"
      input.dispatchEvent(new Event("input", { bubbles: true }))
    JS

    within_frame("theme_preview") do
      assert_selector "h1", text: "Kitchen gear in bulk"
      assert_equal "#ffcc00", evaluate_script(%(document.body.style.getPropertyValue("--color-lime")))
    end

    click_on "Save Theme"
    assert_selector "[data-toast]", text: "Theme saved"
    assert_equal "#ffcc00", stores(:elshohail).reload.theme.accent_color
  end
end
