class Admin::DashboardsController < Admin::BaseController
  def show
    store = Current.store
    @kpis = Dashboard::Kpis.new(store).to_h
    requests = store.quote_requests.includes(:customer)
    @unquoted = requests.where(status: %w[submitted viewed]).order(:created_at).limit(5)
    @revisions = requests.revised.order(:updated_at).limit(5)
    @expiring = requests.quoted.where(expires_at: Time.current..48.hours.from_now).order(:expires_at).limit(5)
    @activity = QuoteEvent.joins(:quote_request).where(quote_requests: { store_id: store.id })
                          .includes(:user, quote_request: :customer).order(created_at: :desc).limit(12)
  end
end
