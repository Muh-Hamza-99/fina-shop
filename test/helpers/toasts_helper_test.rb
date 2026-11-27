require "test_helper"

class ToastsHelperTest < ActionView::TestCase
  test "turbo_stream.toast appends a toast to the container" do
    html = ApplicationController.render(inline: %(<%= turbo_stream.toast("Saved", type: :alert) %>))
    assert_includes html, %(action="append")
    assert_includes html, %(target="toasts")
    assert_includes html, %(data-toast="error")
    assert_includes html, "Saved"
  end
end
