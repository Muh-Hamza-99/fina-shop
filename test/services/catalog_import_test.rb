require "test_helper"

class CatalogImportTest < ActiveSupport::TestCase
  include ActionDispatch::TestProcess::FixtureFile
  setup do
    @store = stores(:elshohail)
    @import = @store.catalog_imports.create!(file: fixture_file_upload("catalog.csv", "text/csv"))
    Catalog::ParseImportJob.perform_now(@import)
  end

  test "parses Arabic headers and flags incomplete rows" do
    assert @import.review?
    rows = @import.rows.index_by { |row| row.value(:name_en) }
    assert_equal 4, rows.size
    assert rows["Display Fridge"].ready?
    assert_equal 650_000, rows["Display Fridge"].price_halalas
    assert_equal [ "missing_price" ], rows["Gas Oven"].issues
    assert rows["Mixer No SKU"].blocked?
  end

  test "publishing creates active products, holds incomplete ones for review and updates existing SKUs" do
    assert_difference -> { @store.products.count }, 2 do # FR-200 and OV-9; MX-20 already exists
      assert_equal 3, Catalog::Publisher.call(@import)
    end

    fridge = @store.products.find_by!(sku: "FR-200")
    assert fridge.active?
    assert_equal [ 12, "تبريد" ], [ fridge.stock_qty, fridge.category.name_ar ]
    assert @store.products.find_by!(sku: "OV-9").needs_review?
    assert_equal 440_000, products(:mixer).reload.base_price_halalas
    assert @import.rows.find { |row| row.value(:name_en) == "Mixer No SKU" }.needs_review?
  end
end
