class Storefront::QuoteRequestsController < Storefront::BaseController
  before_action :require_customer

  def index
    @quote_requests = Current.customer.quote_requests.includes(:items).order(created_at: :desc)
  end

  def show
    @quote_request = Current.customer.quote_requests.includes(:items).find_by!(reference_code: params[:id])
  end

  def create
    result = Quotes::SubmitService.call(store: Current.store, customer: Current.customer, cart: quote_cart,
      buyer_notes: params[:buyer_notes])

    if result.success?
      redirect_to storefront_quote_request_path(result.quote_request), notice: t(".submitted")
    else
      redirect_to storefront_cart_path, alert: { empty: t(".empty"), invalid_lines: t(".invalid_lines") }.fetch(result.error)
    end
  end
end
