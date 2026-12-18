# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_18_225311) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "catalog_import_rows", force: :cascade do |t|
    t.bigint "catalog_import_id", null: false
    t.bigint "product_id"
    t.integer "position", default: 0, null: false
    t.jsonb "data", default: {}, null: false
    t.jsonb "issues", default: [], null: false
    t.string "status", default: "needs_review", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "low_confidence", default: false, null: false
    t.index ["catalog_import_id"], name: "index_catalog_import_rows_on_catalog_import_id"
    t.index ["product_id"], name: "index_catalog_import_rows_on_product_id"
  end

  create_table "catalog_imports", force: :cascade do |t|
    t.bigint "store_id", null: false
    t.bigint "user_id"
    t.string "source_kind", default: "file", null: false
    t.text "source_text"
    t.string "status", default: "pending", null: false
    t.text "error"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["store_id"], name: "index_catalog_imports_on_store_id"
    t.index ["user_id"], name: "index_catalog_imports_on_user_id"
  end

  create_table "categories", force: :cascade do |t|
    t.bigint "store_id", null: false
    t.bigint "parent_id"
    t.string "name_ar", null: false
    t.string "name_en"
    t.text "description_ar"
    t.text "description_en"
    t.integer "position", default: 0, null: false
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["parent_id"], name: "index_categories_on_parent_id"
    t.index ["store_id", "parent_id", "position"], name: "index_categories_on_store_id_and_parent_id_and_position"
    t.index ["store_id"], name: "index_categories_on_store_id"
  end

  create_table "customers", force: :cascade do |t|
    t.bigint "store_id", null: false
    t.string "phone", null: false
    t.string "name"
    t.string "company_name"
    t.string "vat_number"
    t.jsonb "address", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["store_id", "phone"], name: "index_customers_on_store_id_and_phone", unique: true
    t.index ["store_id"], name: "index_customers_on_store_id"
  end

  create_table "order_items", force: :cascade do |t|
    t.bigint "order_id", null: false
    t.bigint "product_id"
    t.integer "position", default: 0, null: false
    t.string "sku_snapshot", null: false
    t.string "name_ar_snapshot", null: false
    t.string "name_en_snapshot"
    t.integer "quantity", null: false
    t.bigint "unit_price_halalas", null: false
    t.bigint "line_total_halalas", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["order_id"], name: "index_order_items_on_order_id"
    t.index ["product_id"], name: "index_order_items_on_product_id"
  end

  create_table "orders", force: :cascade do |t|
    t.bigint "store_id", null: false
    t.bigint "customer_id", null: false
    t.bigint "quote_request_id"
    t.string "number", null: false
    t.string "status", default: "pending_payment", null: false
    t.bigint "subtotal_halalas", default: 0, null: false
    t.bigint "discount_halalas", default: 0, null: false
    t.bigint "shipping_halalas", default: 0, null: false
    t.bigint "vat_halalas", default: 0, null: false
    t.bigint "total_halalas", default: 0, null: false
    t.datetime "paid_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.jsonb "metadata", default: {}, null: false
    t.index ["customer_id"], name: "index_orders_on_customer_id"
    t.index ["quote_request_id"], name: "index_orders_on_quote_request_id", unique: true
    t.index ["store_id", "number"], name: "index_orders_on_store_id_and_number", unique: true
    t.index ["store_id", "status", "created_at"], name: "index_orders_on_store_id_and_status_and_created_at"
    t.index ["store_id"], name: "index_orders_on_store_id"
  end

  create_table "page_visits", force: :cascade do |t|
    t.bigint "store_id", null: false
    t.bigint "product_id"
    t.string "path", null: false
    t.string "visitor_hash", null: false
    t.date "visited_on", null: false
    t.datetime "created_at", null: false
    t.index ["product_id"], name: "index_page_visits_on_product_id"
    t.index ["store_id", "visited_on"], name: "index_page_visits_on_store_id_and_visited_on"
  end

  create_table "payment_transactions", force: :cascade do |t|
    t.bigint "store_id", null: false
    t.bigint "order_id", null: false
    t.string "provider", null: false
    t.string "method_type", null: false
    t.string "external_id"
    t.string "status", default: "initiated", null: false
    t.bigint "amount_halalas", null: false
    t.string "currency", default: "SAR", null: false
    t.string "checkout_url"
    t.string "idempotency_key", null: false
    t.jsonb "metadata", default: {}, null: false
    t.jsonb "raw_response", default: {}, null: false
    t.datetime "paid_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["idempotency_key"], name: "index_payment_transactions_on_idempotency_key", unique: true
    t.index ["order_id"], name: "index_payment_transactions_on_order_id"
    t.index ["provider", "external_id"], name: "index_payment_transactions_on_provider_and_external_id", unique: true
    t.index ["store_id"], name: "index_payment_transactions_on_store_id"
  end

  create_table "phone_otps", force: :cascade do |t|
    t.bigint "store_id", null: false
    t.string "phone", null: false
    t.string "code_digest", null: false
    t.datetime "expires_at", null: false
    t.integer "attempts", default: 0, null: false
    t.datetime "verified_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["store_id", "phone", "created_at"], name: "index_phone_otps_on_store_id_and_phone_and_created_at"
    t.index ["store_id"], name: "index_phone_otps_on_store_id"
  end

  create_table "price_tiers", force: :cascade do |t|
    t.bigint "product_id", null: false
    t.integer "min_quantity", null: false
    t.bigint "unit_price_halalas", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["product_id"], name: "index_price_tiers_on_product_id"
    t.check_constraint "min_quantity >= 2", name: "price_tiers_min_quantity_at_least_two"
    t.check_constraint "unit_price_halalas > 0", name: "price_tiers_price_positive"
    t.unique_constraint ["product_id", "min_quantity"], deferrable: :deferred
  end

  create_table "products", force: :cascade do |t|
    t.bigint "store_id", null: false
    t.bigint "category_id"
    t.string "sku", null: false
    t.string "name_ar", null: false
    t.string "name_en"
    t.text "description_ar"
    t.text "description_en"
    t.bigint "base_price_halalas"
    t.integer "min_order_qty", default: 1, null: false
    t.boolean "show_price"
    t.boolean "featured", default: false, null: false
    t.string "status", default: "draft", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "stock_qty", default: 0, null: false
    t.index ["category_id"], name: "index_products_on_category_id"
    t.index ["store_id", "sku"], name: "index_products_on_store_id_and_sku", unique: true
    t.index ["store_id", "status"], name: "index_products_on_store_id_and_status"
    t.index ["store_id"], name: "index_products_on_store_id"
    t.check_constraint "base_price_halalas >= 0", name: "products_price_not_negative"
    t.check_constraint "min_order_qty >= 1", name: "products_moq_positive"
    t.check_constraint "stock_qty >= 0", name: "products_stock_not_negative"
  end

  create_table "quote_events", force: :cascade do |t|
    t.bigint "quote_request_id", null: false
    t.bigint "user_id"
    t.string "actor_type", null: false
    t.string "action", null: false
    t.text "note"
    t.jsonb "metadata", default: {}, null: false
    t.datetime "created_at", null: false
    t.index ["quote_request_id", "created_at"], name: "index_quote_events_on_quote_request_id_and_created_at"
    t.index ["quote_request_id"], name: "index_quote_events_on_quote_request_id"
    t.index ["user_id"], name: "index_quote_events_on_user_id"
  end

  create_table "quote_items", force: :cascade do |t|
    t.bigint "quote_request_id", null: false
    t.bigint "product_id"
    t.integer "position", default: 0, null: false
    t.string "sku_snapshot", null: false
    t.string "name_ar_snapshot", null: false
    t.string "name_en_snapshot"
    t.integer "requested_qty", null: false
    t.bigint "requested_unit_price_halalas"
    t.integer "quoted_qty"
    t.bigint "quoted_unit_price_halalas"
    t.bigint "line_total_halalas"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["product_id"], name: "index_quote_items_on_product_id"
    t.index ["quote_request_id"], name: "index_quote_items_on_quote_request_id"
    t.check_constraint "requested_qty >= 1", name: "quote_items_requested_qty_positive"
  end

  create_table "quote_requests", force: :cascade do |t|
    t.bigint "store_id", null: false
    t.bigint "customer_id", null: false
    t.string "reference_code", null: false
    t.string "public_token", null: false
    t.string "status", default: "submitted", null: false
    t.text "buyer_notes"
    t.text "merchant_notes"
    t.text "rejection_reason"
    t.bigint "subtotal_halalas", default: 0, null: false
    t.bigint "discount_halalas", default: 0, null: false
    t.bigint "shipping_halalas", default: 0, null: false
    t.bigint "vat_halalas", default: 0, null: false
    t.bigint "total_halalas", default: 0, null: false
    t.datetime "quoted_at"
    t.datetime "expires_at"
    t.datetime "responded_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["customer_id"], name: "index_quote_requests_on_customer_id"
    t.index ["public_token"], name: "index_quote_requests_on_public_token", unique: true
    t.index ["store_id", "reference_code"], name: "index_quote_requests_on_store_id_and_reference_code", unique: true
    t.index ["store_id", "status", "created_at"], name: "index_quote_requests_on_store_id_and_status_and_created_at"
    t.index ["store_id"], name: "index_quote_requests_on_store_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "stock_adjustments", force: :cascade do |t|
    t.bigint "store_id", null: false
    t.bigint "product_id", null: false
    t.bigint "user_id"
    t.integer "delta", null: false
    t.integer "quantity_after", null: false
    t.string "reason", null: false
    t.datetime "created_at", null: false
    t.index ["product_id", "created_at"], name: "index_stock_adjustments_on_product_id_and_created_at"
    t.index ["product_id"], name: "index_stock_adjustments_on_product_id"
    t.index ["store_id"], name: "index_stock_adjustments_on_store_id"
    t.index ["user_id"], name: "index_stock_adjustments_on_user_id"
  end

  create_table "stores", force: :cascade do |t|
    t.string "name_ar", null: false
    t.string "name_en"
    t.text "description_ar"
    t.text "description_en"
    t.string "subdomain", null: false
    t.string "custom_domain"
    t.string "email"
    t.string "phone"
    t.string "whatsapp_phone"
    t.string "website"
    t.string "country_code", default: "SA", null: false
    t.string "region"
    t.string "city"
    t.string "district"
    t.string "street"
    t.string "building_number"
    t.string "postal_code"
    t.string "unified_number_700"
    t.string "cr_number"
    t.string "vat_number"
    t.boolean "zatca_enabled", default: false, null: false
    t.boolean "show_prices_default", default: true, null: false
    t.boolean "show_stock_default", default: false, null: false
    t.boolean "pos_sync_enabled", default: false, null: false
    t.string "fina_merchant_id"
    t.string "subscription_status", default: "trialing", null: false
    t.datetime "trial_ends_at"
    t.jsonb "theme_config", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "quote_sequence", default: 0, null: false
    t.integer "order_sequence", default: 0, null: false
    t.datetime "onboarding_completed_at"
    t.index ["custom_domain"], name: "index_stores_on_custom_domain", unique: true
    t.index ["subdomain"], name: "index_stores_on_subdomain", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.bigint "store_id", null: false
    t.string "name", null: false
    t.string "email_address", null: false
    t.string "password_digest", null: false
    t.string "role", default: "staff", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
    t.index ["store_id"], name: "index_users_on_store_id"
  end

  create_table "whatsapp_messages", force: :cascade do |t|
    t.bigint "store_id", null: false
    t.bigint "quote_request_id"
    t.string "wa_message_id"
    t.string "direction", null: false
    t.string "phone", null: false
    t.string "delivery_status", default: "queued", null: false
    t.string "message_kind", default: "text", null: false
    t.text "body"
    t.jsonb "raw_payload", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["quote_request_id"], name: "index_whatsapp_messages_on_quote_request_id"
    t.index ["store_id", "phone", "created_at"], name: "index_whatsapp_messages_on_store_id_and_phone_and_created_at"
    t.index ["store_id"], name: "index_whatsapp_messages_on_store_id"
    t.index ["wa_message_id"], name: "index_whatsapp_messages_on_wa_message_id", unique: true
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "catalog_import_rows", "catalog_imports", on_delete: :cascade
  add_foreign_key "catalog_import_rows", "products", on_delete: :nullify
  add_foreign_key "catalog_imports", "stores"
  add_foreign_key "catalog_imports", "users", on_delete: :nullify
  add_foreign_key "categories", "categories", column: "parent_id"
  add_foreign_key "categories", "stores"
  add_foreign_key "customers", "stores"
  add_foreign_key "order_items", "orders", on_delete: :cascade
  add_foreign_key "order_items", "products", on_delete: :nullify
  add_foreign_key "orders", "customers"
  add_foreign_key "orders", "quote_requests"
  add_foreign_key "orders", "stores"
  add_foreign_key "page_visits", "products", on_delete: :nullify
  add_foreign_key "page_visits", "stores"
  add_foreign_key "payment_transactions", "orders"
  add_foreign_key "payment_transactions", "stores"
  add_foreign_key "phone_otps", "stores"
  add_foreign_key "price_tiers", "products", on_delete: :cascade
  add_foreign_key "products", "categories", on_delete: :nullify
  add_foreign_key "products", "stores"
  add_foreign_key "quote_events", "quote_requests", on_delete: :cascade
  add_foreign_key "quote_events", "users", on_delete: :nullify
  add_foreign_key "quote_items", "products", on_delete: :nullify
  add_foreign_key "quote_items", "quote_requests", on_delete: :cascade
  add_foreign_key "quote_requests", "customers"
  add_foreign_key "quote_requests", "stores"
  add_foreign_key "sessions", "users"
  add_foreign_key "stock_adjustments", "products", on_delete: :cascade
  add_foreign_key "stock_adjustments", "stores"
  add_foreign_key "stock_adjustments", "users", on_delete: :nullify
  add_foreign_key "users", "stores"
  add_foreign_key "whatsapp_messages", "quote_requests", on_delete: :nullify
  add_foreign_key "whatsapp_messages", "stores"
end
