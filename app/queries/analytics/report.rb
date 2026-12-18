module Analytics
  # Wholesale funnel and quote metrics for a store over the last N days, cached until data changes.
  class Report
    RANGES = [ 7, 30, 90 ].freeze
    WON = %w[accepted converted_to_order].freeze

    attr_reader :days

    def initialize(store, days: 30)
      @store = store
      @days = days.to_i.presence_in(RANGES) || 30
      @from = (@days - 1).days.ago.to_date
    end

    def to_h
      Rails.cache.fetch([ "analytics-report", @store.id, @days, cache_version ]) { compute }
    end

    private
      def compute
        visits = @store.page_visits.where(visited_on: @from..)
        requests = @store.quote_requests.where(created_at: @from.beginning_of_day..)
        quoted = requests.where.not(quoted_at: nil)
        accepted = requests.where(status: WON).count
        paid = @store.orders.paid.where(quote_request_id: requests.select(:id)).count
        {
          days: @days,
          funnel: [
            [ :page_views, visits.count ], [ :visitors, visits.distinct.count(:visitor_hash) ], [ :product_views, visits.where.not(product_id: nil).count ],
            [ :requests, requests.count ], [ :quoted, quoted.count ], [ :accepted, accepted ], [ :paid, paid ]
          ],
          quote_to_accept: percent(accepted, quoted.count),
          quote_to_paid: percent(paid, quoted.count),
          average_quote_halalas: quoted.average(:total_halalas)&.round || 0,
          median_response_hours: median_response_hours(quoted),
          requests_per_day: per_day(requests.group("DATE(quote_requests.created_at AT TIME ZONE 'Asia/Riyadh')").count),
          top_products: top_products(visits),
          top_categories: top_categories(requests)
        }
      end

      def percent(part, whole) = whole.zero? ? 0.0 : (part * 100.0 / whole).round(1)

      # Hours from the request to the store's first quotation.
      def median_response_hours(quoted)
        seconds = QuoteEvent.where(action: "quote", quote_request_id: quoted.select(:id))
          .group(:quote_request_id).minimum(:created_at)
          .map { |id, at| at - created_at_by_id(quoted)[id] }
        return nil if seconds.empty?

        sorted = seconds.sort
        middle = sorted.size / 2
        median = sorted.size.odd? ? sorted[middle] : (sorted[middle - 1] + sorted[middle]) / 2
        (median / 3600.0).round(1)
      end

      def created_at_by_id(quoted) = @created_at_by_id ||= quoted.pluck(:id, :created_at).to_h

      def per_day(counts)
        counts = counts.transform_keys(&:to_date)
        (@from..Date.current).map { |day| [ day, counts.fetch(day, 0) ] }
      end

      def top_products(visits)
        counts = visits.where.not(product_id: nil).group(:product_id).order(count_all: :desc).limit(10).count
        products = @store.products.where(id: counts.keys).index_by(&:id)
        counts.filter_map { |id, views| [ products[id], views ] if products[id] }
      end

      def top_categories(requests)
        counts = QuoteItem.joins(product: :category).where(quote_request_id: requests.select(:id))
          .group("categories.id").distinct.count(:quote_request_id).sort_by { |_, count| -count }.first(8)
        categories = @store.categories.where(id: counts.map(&:first)).index_by(&:id)
        counts.filter_map { |id, count| [ categories[id], count ] if categories[id] }
      end

      def cache_version
        [ @store.quote_requests.maximum(:updated_at)&.to_f, @store.quote_requests.count, @store.orders.maximum(:updated_at)&.to_f,
          Time.current.beginning_of_hour.to_i ]
      end
  end
end
