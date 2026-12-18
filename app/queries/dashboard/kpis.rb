module Dashboard
  # The dashboard's KPI strip for one store, cached until any quote, order or product changes.
  class Kpis
    NEEDS_REPLY = %w[submitted viewed revised].freeze
    WON = %w[accepted converted_to_order].freeze

    def initialize(store)
      @store = store
    end

    def to_h
      Rails.cache.fetch([ "dashboard-kpis", @store.id, cache_version ]) { compute }
    end

    private
      def compute
        products = @store.products.group(:status).count
        requests = @store.quote_requests.group(:status).count
        pending = @store.orders.pending_payment
        {
          products_total: products.values.sum,
          products_active: products.fetch("active", 0),
          products_needing_attention: products.fetch("draft", 0) + products.fetch("needs_review", 0),
          requests_needs_reply: requests.values_at(*NEEDS_REPLY).compact.sum,
          requests_awaiting_buyer: requests.fetch("quoted", 0),
          accepted_value_halalas: @store.quote_requests.where(status: WON).sum(:total_halalas),
          accepted_count: requests.values_at(*WON).compact.sum,
          pending_payments_halalas: pending.sum(:total_halalas),
          pending_payments_count: pending.count
        }
      end

      # Changes whenever a quote, order or product is created or updated.
      def cache_version
        [ @store.quote_requests, @store.orders, @store.products ].map { |scope| [ scope.count, scope.maximum(:updated_at)&.to_f ] }
      end
  end
end
