module Seeds
  # Builds the demo store through the app's own services, so quotes, orders, timelines and
  # WhatsApp threads are exactly what real use would produce.
  module Demo
    SUBDOMAIN = "elshohail"
    OWNER_EMAIL = "demo@fina.shop"
    OWNER_PASSWORD = "demo-password"

    module_function

    def run(subdomain: SUBDOMAIN)
      store = create_store(subdomain)
      owner = create_owner(store)
      categories = create_categories(store)
      products = create_products(store, categories)
      customers = create_customers(store)
      create_quotes(store, owner, products, customers) if store.quote_requests.none?
      store
    end

    STORE_ATTRIBUTES = {
      name_ar: "الشهيل للمعدات التجارية", name_en: "Elshohail Commercial Equipment",
      description_ar: "معدات المطابخ التجارية للمطاعم والمخابز والفنادق في المنطقة الشرقية.",
      description_en: "Commercial kitchen equipment for restaurants, bakeries and hotels across the Eastern Province.",
      email: "sales@elshohail.example", phone: "0501234567", whatsapp_phone: "0501234567", website: "elshohail.example",
      region: "المنطقة الشرقية", city: "الدمام", district: "الفيصلية", street: "طريق الملك فهد", building_number: "1234", postal_code: "32272",
      unified_number_700: "7001234567", cr_number: "2050012345", vat_number: "300000000000003"
    }.freeze

    # Fills in anything missing on an existing store, without overwriting what's there.
    def create_store(subdomain)
      store = Store.find_or_initialize_by(subdomain: subdomain)
      STORE_ATTRIBUTES.each { |attribute, value| store[attribute] = value if store[attribute].blank? }
      store.show_stock_default = true if store.new_record?
      store.onboarding_completed_at ||= Time.current
      store.save!
      store
    end

    def create_owner(store)
      email = store.subdomain == SUBDOMAIN ? OWNER_EMAIL : "demo+#{store.subdomain}@fina.shop"
      User.find_or_create_by!(email_address: email) do |user|
        user.assign_attributes(store: store, name: "عبدالله الشهيل", role: "owner", password: OWNER_PASSWORD)
      end
    end

    def create_categories(store)
      category = ->(name_ar, name_en, parent = nil) do
        store.categories.find_or_create_by!(name_ar: name_ar, parent: parent) { |c| c.name_en = name_en }
      end
      ovens = category.("أفران", "Ovens")
      {
        ovens: ovens,
        commercial_ovens: category.("أفران تجارية", "Commercial Ovens", ovens),
        pizza_ovens: category.("أفران بيتزا", "Pizza Ovens", ovens),
        mixers: category.("خلاطات عجين", "Dough Mixers"),
        refrigeration: category.("تبريد", "Refrigeration")
      }
    end

    # [sku, category, name_ar, name_en, price SAR, MOQ, stock, tiers {qty => SAR}, extra]
    PRODUCTS = [
      [ "MX-20", :mixers, "خلاط عجين حلزوني 20 لتر", "Spiral Dough Mixer 20L", "4,500", 2, 40, { 5 => "4,200", 15 => "3,900" }, { featured: true } ],
      [ "MX-40", :mixers, "خلاط عجين حلزوني 40 لتر", "Spiral Dough Mixer 40L", "7,800", 1, 18, { 5 => "7,400" }, { featured: true } ],
      [ "MX-PL10", :mixers, "خلاط كوكب 10 لتر", "Planetary Mixer 10L", "2,350", 2, 60, { 10 => "2,150" }, {} ],
      [ "OV-CONV5", :commercial_ovens, "فرن حراري 5 صواني", "Convection Oven, 5 Trays", "12,900", 1, 9, { 3 => "12,400" }, { featured: true } ],
      [ "OV-DECK2", :commercial_ovens, "فرن طبقات طابقين", "Two-Deck Bakery Oven", "18,500", 1, 4, {}, {} ],
      [ "OV-PZ-ST", :pizza_ovens, "فرن بيتزا حجري", "Stone Pizza Oven", "9,750", 1, 6, {}, {} ],
      [ "OV-1", :commercial_ovens, "فرن كهربائي بصينية واحدة", "Single-layer Electric Oven", nil, 1, 25, {}, { show_price: false } ],
      [ "RF-UC2", :refrigeration, "ثلاجة تحت الكاونتر بابين", "Two-Door Undercounter Fridge", "5,200", 1, 14, { 4 => "4,950" }, {} ]
    ].freeze

    def create_products(store, categories)
      products = PRODUCTS.to_h do |sku, category, name_ar, name_en, price, moq, stock, tiers, extra|
        product = store.products.find_or_create_by!(sku: sku) do |p|
          p.assign_attributes(category: categories.fetch(category), name_ar: name_ar, name_en: name_en, base_price: price,
            min_order_qty: moq, status: "active", **extra)
          tiers.each { |quantity, unit_price| p.price_tiers.build(min_quantity: quantity, unit_price: unit_price) }
        end
        Inventory::AdjustService.call(product: product, set_to: stock, reason: "manual_count") if product.stock_qty.zero? && product.stock_adjustments.none?
        [ sku, product ]
      end

      # An imported product still missing its price: exactly the gap the "needs review" status catches.
      store.products.find_or_create_by!(sku: "IMP-0042") do |p|
        p.assign_attributes(name_ar: "عجانة عجين مستوردة", name_en: "Imported Dough Sheeter", status: "needs_review")
      end
      products
    end

    def create_customers(store)
      [
        [ "0551112222", "فهد الحربي", "Nakhla Mart", "300000000000013", "الدمام" ],
        [ "0553334444", "سارة القحطاني", "Wahat Bakeries", nil, "الخبر" ],
        [ "0556667777", "Omar Saleh", "Red Sea Supplies", "300000000000023", "جدة" ],
        [ "0558889999", "نورة العتيبي", "Najd Hotels", nil, "الرياض" ]
      ].map do |phone, name, company, vat, city|
        store.customers.find_or_create_by!(phone: phone) { |c| c.assign_attributes(name: name, company_name: company, vat_number: vat, city: city) }
      end
    end

    def create_quotes(store, owner, products, customers)
      nakhla, wahat, red_sea, najd = customers

      request = ->(customer, lines, notes) do
        cart = QuoteCart.new({}, store)
        lines.each { |sku, quantity| cart.set(products.fetch(sku), quantity) }
        Quotes::SubmitService.call(store: store, customer: customer, cart: cart, buyer_notes: notes).quote_request
      end
      quote = ->(quote_request, prices, shipping: "", discount: "", message: nil) do
        items = quote_request.items.to_h { |item| [ item.id.to_s, { quantity: item.requested_qty.to_s, unit_price: prices.fetch(item.sku_snapshot) } ] }
        Quotes::SendQuoteService.call(quote_request: quote_request, user: owner, params: {
          items: items, shipping: shipping, discount: discount, valid_until: 10.days.from_now.to_date.to_s, message: message
        })
        Whatsapp::NotifyQuoteJob.perform_now(quote_request)
        quote_request
      end
      pay = ->(quote_request, method_type) do
        order = quote_request.order
        transaction = order.payment_transactions.create!(store: store, provider: "demo", method_type: method_type, amount_halalas: order.total_halalas)
        Payments::SettleOrderService.call(transaction, verdict: { status: "paid", amount_halalas: order.total_halalas, currency: "SAR", raw: { seeded: true } })
      end

      # New, and viewed: waiting for the merchant.
      request.(najd, { "OV-CONV5" => 2, "RF-UC2" => 4 }, "For our new hotel kitchen in Riyadh. Delivery in January.")
      viewed = request.(red_sea, { "MX-PL10" => 10, "OV-1" => 3 }, "Please include installation if possible.")
      Quotes::TransitionService.call(viewed, :view, actor: "merchant", user: owner)

      # Quoted, waiting for the buyer (with its WhatsApp message).
      quote.(request.(nakhla, { "MX-20" => 6 }, "Deliver to our Dammam warehouse please."), { "MX-20" => "4,200" },
        shipping: "500", message: "Delivery to Dammam within 3 working days.")

      # Revision requested after a first quote.
      revised = quote.(request.(wahat, { "MX-40" => 5, "OV-DECK2" => 1 }, nil), { "MX-40" => "7,400", "OV-DECK2" => "18,500" })
      Whatsapp::InboundProcessor.call(store: store, payload: Whatsapp::SimulatedWebhook.button_reply(
        phone: wahat.phone, button_id: "revise:#{revised.public_token}", title: "✏️ تعديل · Revise"))

      # Accepted on WhatsApp, payment pending.
      accepted = quote.(request.(red_sea, { "OV-PZ-ST" => 2 }, nil), { "OV-PZ-ST" => "9,500" }, shipping: "750")
      Whatsapp::InboundProcessor.call(store: store, payload: Whatsapp::SimulatedWebhook.button_reply(
        phone: red_sea.phone, button_id: "accept:#{accepted.public_token}", title: "✅ قبول · Accept"))

      # Accepted and paid: an order with a ZATCA tax invoice.
      paid = quote.(request.(nakhla, { "MX-20" => 15, "MX-PL10" => 10 }, "Monthly restock."), { "MX-20" => "3,900", "MX-PL10" => "2,150" },
        discount: "1,500", message: "Thank you for your continued business.")
      Quotes::TransitionService.call(paid, :accept, actor: "buyer")
      pay.(paid.reload, "fina_pay")

      # Declined, and expired.
      rejected = quote.(request.(najd, { "OV-DECK2" => 2 }, nil), { "OV-DECK2" => "18,900" })
      Quotes::TransitionService.call(rejected, :reject, actor: "buyer", note: "Over our budget for this quarter.")
      expired = quote.(request.(wahat, { "RF-UC2" => 2 }, nil), { "RF-UC2" => "5,200" })
      expired.update_columns(expires_at: 1.hour.ago)
      Quotes::ExpireJob.perform_now
    end
  end
end
