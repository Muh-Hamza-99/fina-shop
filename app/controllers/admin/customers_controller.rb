class Admin::CustomersController < Admin::BaseController
  def index
    @customers = Current.store.customers.order(created_at: :desc)
    @customers = @customers.search(params[:q]) if params[:q].present?
    @request_stats = Current.store.quote_requests.group(:customer_id).pluck(:customer_id, Arel.sql("COUNT(*)"), Arel.sql("MAX(created_at)"))
                            .to_h { |id, count, last| [ id, { count: count, last: last } ] }
  end

  # Grants or removes net payment terms.
  def update
    customer = Current.store.customers.find(params[:id])
    customer.update!(net_terms_days: params.dig(:customer, :net_terms_days).presence)
    redirect_to admin_customers_path, notice: t(".saved", name: customer.display_name)
  end
end
