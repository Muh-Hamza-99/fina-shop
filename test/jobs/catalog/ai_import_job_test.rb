require "test_helper"

class Catalog::AiImportJobTest < ActiveJob::TestCase
  setup do
    Ai::StubClient.reset!
    @import = stores(:elshohail).catalog_imports.create!(source_kind: "text", source_text: "خلاط 20 لتر MX-77 بسعر 4500 ريال\nفرن غاز")
  end

  test "extracted rows land in review, unsure ones flagged" do
    blank = CatalogImportRow::FIELDS.index_with("")
    Ai::StubClient.responses << { products: [
      blank.merge(sku: "MX-77", name_ar: "خلاط 20 لتر", name_en: "Mixer 20L", price: "4500", category: "خلاطات", confident: true),
      blank.merge(sku: "OV-G", name_ar: "فرن غاز", name_en: "Gas Oven", category: "أفران", confident: false)
    ] }

    Catalog::AiImportJob.perform_now(@import)

    assert @import.reload.review?
    assert_includes Ai::StubClient.requests.last[:prompt], "MX-77"
    mixer, oven = @import.rows.to_a
    assert mixer.ready?
    assert_equal %w[missing_price low_confidence], oven.issues
  end

  test "AI failures mark the import failed" do
    Ai::StubClient.responses << Ai::Error.new("The model declined this request")
    Catalog::AiImportJob.perform_now(@import)
    assert @import.reload.failed?
    assert_equal "The model declined this request", @import.error
  end
end
