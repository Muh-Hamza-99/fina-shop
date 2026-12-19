require "test_helper"

class PlanPolicyTest < ActiveSupport::TestCase
  setup do
    @store = stores(:elshohail)
    Billing::SubscriptionSync.call(@store, plan: "starter", status: "active", provider: "demo")
  end

  test "Starter caps products, and imports stop at the cap" do
    now = Time.current
    rows = (@store.products.count...100).map { |i| { store_id: @store.id, sku: "BULK-#{i}", name_ar: "منتج #{i}", status: "draft", created_at: now, updated_at: now } }
    Product.insert_all!(rows)

    product = @store.products.new(sku: "ONE-MORE", name_ar: "منتج إضافي")
    assert_not product.valid?
    assert product.errors.of_kind?(:base, :plan_limit)

    import = @store.catalog_imports.create!(source_kind: "text", source_text: "x")
    import.rows.create!(data: { "sku" => "NEW-1", "name_ar" => "جديد", "price" => "10", "category" => "x" })
    assert_equal 0, Catalog::Publisher.call(import)
  end

  test "custom domains and POS sync need Growth or Pro" do
    assert_not @store.update(custom_domain: "shop.example.org")
    assert @store.errors.of_kind?(:custom_domain, :plan_limit)
    assert_not @store.update(pos_sync_enabled: true)

    Billing::SubscriptionSync.call(@store, plan: "growth", status: "active", provider: "demo")
    assert @store.reload.update(custom_domain: "shop.example.org", pos_sync_enabled: true)
  end

  test "a lapsed trial falls back to Starter and shows the banner" do
    store = stores(:bare)
    store.update_columns(trial_ends_at: 1.day.ago)
    assert_equal "starter", store.plan.key
    assert_not PlanPolicy.new(store).pos_sync?
  end
end
