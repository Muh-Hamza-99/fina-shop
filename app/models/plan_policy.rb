# What a store's current plan allows (see Plan). The one place limits are decided.
class PlanPolicy
  def initialize(store)
    @store = store
    @plan = store.plan
  end

  def can_add_products?(count = 1) = @plan.max_products.nil? || @store.products.count + count <= @plan.max_products
  def can_add_staff? = @plan.max_staff.nil? || @store.users.count < @plan.max_staff
  def custom_domain? = @plan.custom_domain
  def pos_sync? = @plan.pos_sync

  def product_limit = @plan.max_products
  def staff_limit = @plan.max_staff
end
