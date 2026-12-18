require "test_helper"

class Admin::CatalogImportsControllerTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper

  setup do
    host! Hosts.admin_host
    sign_in_as users(:elshohail_owner)
  end

  test "upload, fix a row inline and publish" do
    perform_enqueued_jobs do
      post admin_catalog_imports_path, params: { catalog_import: { file: fixture_file_upload("catalog.csv", "text/csv") } }
    end
    import = CatalogImport.last
    assert_redirected_to admin_catalog_import_path(import)

    get admin_catalog_import_path(import, filter: "needs_review")
    assert_select "#import_rows turbo-frame", 2

    blocked = import.rows.find(&:blocked?)
    patch admin_catalog_import_row_path(blocked), params: { row: { sku: "MX-NS" } }
    assert blocked.reload.ready?

    post publish_admin_catalog_import_path(import)
    assert stores(:elshohail).products.exists?(sku: "MX-NS")
  end

  test "another store's imports and rows are not reachable" do
    other = stores(:bare).catalog_imports.create!(file: fixture_file_upload("catalog.csv", "text/csv"))
    row = other.rows.create!(data: { "sku" => "X" })
    get admin_catalog_import_path(other)
    assert_response :not_found
    patch admin_catalog_import_row_path(row), params: { row: { sku: "Y" } }
    assert_response :not_found
  end
end
