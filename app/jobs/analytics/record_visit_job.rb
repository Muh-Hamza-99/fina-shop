module Analytics
  class RecordVisitJob < ApplicationJob
    queue_as :low

    def perform(store_id:, path:, visitor_hash:, visited_on:, product_id: nil)
      PageVisit.create!(store_id: store_id, product_id: product_id, path: path.to_s.first(500), visitor_hash: visitor_hash,
        visited_on: visited_on, created_at: Time.current)
    end
  end
end
