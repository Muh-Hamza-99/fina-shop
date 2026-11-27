require "application_system_test_case"

class ToastsTest < ApplicationSystemTestCase
  test "flash messages and JavaScript events show dismissible toasts" do
    visit_host Hosts.admin_host, "/session/new?locale=en"
    fill_in "Email", with: users(:elshohail_owner).email_address
    fill_in "Password", with: "wrong"
    click_on "Sign In", class: "btn-primary"

    assert_selector "[data-toast=error][role=alert]", text: "Invalid credentials."
    within("[data-toast=error]") { click_on "Dismiss" }
    assert_no_selector "[data-toast=error]"

    execute_script(%(window.dispatchEvent(new CustomEvent("toast", { detail: { message: "Link copied", type: "success" } }))))
    assert_selector "[data-toast=success][role=status]", text: "Link copied"
  end
end
