# Subscription plans and their limits. Prices are placeholders until FinaShop sets its pricing;
# nil limits mean unlimited. Stripe prices: STRIPE_PRICE_<KEY> (or credentials stripe.prices.<key>).
Plan = Data.define(:key, :price_halalas, :max_products, :max_staff, :custom_domain, :pos_sync) do
  def self.all = Plan::PLANS.values
  def self.paid = Plan::PLANS.values_at("starter", "growth", "pro")
  def self.find(key) = Plan::PLANS.fetch(key.to_s)

  # The plan whose limits apply to a store right now. Trials get Growth; a lapsed store falls back to Starter.
  def self.for(store)
    if store.trialing?
      store.trial_expired? ? find("starter") : find("trial")
    elsif store.canceled?
      find("starter")
    else
      find(store.subscription&.plan || "starter")
    end
  end

  def paid? = key != "trial"

  def stripe_price
    Rails.application.credentials.dig(:stripe, :prices, key.to_sym) || ENV["STRIPE_PRICE_#{key.upcase}"]
  end
end

Plan::PLANS = {
  "trial" => Plan.new(key: "trial", price_halalas: 0, max_products: 1_000, max_staff: 5, custom_domain: true, pos_sync: true),
  "starter" => Plan.new(key: "starter", price_halalas: 19_900, max_products: 100, max_staff: 1, custom_domain: false, pos_sync: false),
  "growth" => Plan.new(key: "growth", price_halalas: 44_900, max_products: 1_000, max_staff: 5, custom_domain: true, pos_sync: true),
  "pro" => Plan.new(key: "pro", price_halalas: 89_900, max_products: nil, max_staff: nil, custom_domain: true, pos_sync: true)
}.freeze
