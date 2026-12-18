class Admin::CustomersController < Admin::BaseController
  def index
    @customers = Current.store.customers.order(created_at: :desc)
    @customers = @customers.search(params[:q]) if params[:q].present?
    @request_stats = Current.store.quote_requests.group(:customer_id).pluck(:customer_id, Arel.sql("COUNT(*)"), Arel.sql("MAX(created_at)"))
                            .to_h { |id, count, last| [ id, { count: count, last: last } ] }
  end
end
