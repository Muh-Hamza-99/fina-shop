class Admin::CustomersController < Admin::BaseController
  def index
    @customers = Current.store.customers.order(created_at: :desc)
    @customers = @customers.search(params[:q]) if params[:q].present?
  end
end
