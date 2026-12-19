# A store's subscription with the billing provider (see Billing).
class StoreSubscription < ApplicationRecord
  belongs_to :store

  validates :plan, inclusion: { in: Plan::PLANS.keys - [ "trial" ] }
  validates :provider, presence: true
end
