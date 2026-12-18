module PosSync
  # Applies stock counts reported by the POS: { "items" => [{ "sku" => "MX-20", "quantity" => 12 }] }.
  # Products are matched by their POS code, else by SKU. Returns [updated SKUs, unknown SKUs].
  module StockUpdate
    def self.call(store, payload)
      updated, unknown = [], []
      Array(payload["items"]).each do |item|
        sku, quantity = item["sku"].to_s.strip, Integer(item["quantity"], exception: false)
        product = store.products.find_by(external_pos_sku: sku) || store.products.find_by(sku: sku.upcase)
        next unknown << sku unless product && quantity && quantity >= 0

        Inventory::AdjustService.call(product: product, set_to: quantity, reason: "pos_sync")
        updated << product.sku
      end
      store.pos_sync_events.create!(direction: "inbound", event_type: "stock.updated", status: "received",
        payload: payload.slice("items").merge("unknown" => unknown))
      [ updated, unknown ]
    end
  end
end
