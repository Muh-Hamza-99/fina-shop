class Storefront::QuoteRequestsController < Storefront::BaseController
  rate_limit to: 10, within: 10.minutes, only: :create, by: -> { "#{Current.store.id}:#{request.remote_ip}" },
    with: -> { redirect_to storefront_cart_path, alert: t("storefront.flash.rate_limited") }
  before_action :require_customer

  def index
    @quote_requests = Current.customer.quote_requests.includes(:items).order(created_at: :desc)
  end

  def show
    @quote_request = Current.customer.quote_requests.includes(:items).find_by!(reference_code: params[:id])
  end

  def reorder
    quote_request = Current.customer.quote_requests.includes(:items).find_by!(reference_code: params[:id])
    result = Quotes::ReorderService.call(quote_request: quote_request, cart: quote_cart)

    if result.skipped.any?
      redirect_to storefront_cart_path, alert: t(".partly_added", count: result.added, products: result.skipped.to_sentence)
    else
      redirect_to storefront_cart_path, notice: t(".added")
    end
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
