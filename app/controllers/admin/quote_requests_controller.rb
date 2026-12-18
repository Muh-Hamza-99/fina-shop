class Admin::QuoteRequestsController < Admin::BaseController
  FILTERS = {
    "needs_reply" => %w[submitted viewed revised],
    "awaiting_buyer" => %w[quoted],
    "closed" => %w[accepted rejected expired converted_to_order]
  }.freeze

  def index
    @filter = FILTERS.key?(params[:filter]) ? params[:filter] : "all"
    @quote_requests = Current.store.quote_requests.includes(:customer, :items).order(created_at: :desc)
    @quote_requests = @quote_requests.where(status: FILTERS[@filter]) if FILTERS.key?(@filter)
    @quote_requests = search(@quote_requests, params[:q]) if params[:q].present?
    @counts = Current.store.quote_requests.group(:status).count
  end

  def show
    @quote_request = find_quote_request
    if @quote_request.submitted?
      Quotes::TransitionService.call(@quote_request, :view, actor: "merchant", user: Current.user)
    end
  end

  private
    def find_quote_request
      Current.store.quote_requests.includes(:customer, :items, events: :user).find_by!(reference_code: params[:id])
    end

    def search(scope, query)
      term = "%#{QuoteRequest.sanitize_sql_like(query.strip)}%"
      scope.joins(:customer).where("quote_requests.reference_code ILIKE :term OR customers.name ILIKE :term OR " \
        "customers.company_name ILIKE :term OR customers.phone ILIKE :term", term: term)
    end
end
