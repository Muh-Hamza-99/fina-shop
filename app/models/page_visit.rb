# One storefront page view, for analytics. Recorded asynchronously by Analytics::RecordVisitJob.
class PageVisit < ApplicationRecord
  belongs_to :store
  belongs_to :product, optional: true
end
