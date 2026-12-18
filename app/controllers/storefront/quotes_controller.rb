# The buyer's quotation, opened from a secret link (/quotes/:token) without signing in,
# so it can be shared over WhatsApp. Buyers accept, reject or ask for a revision here.
class Storefront::QuotesController < Storefront::BaseController
  before_action :set_quote_request

  def show
  end

  def accept
    respond_to_transition(:accept, notice: t(".accepted"))
  end

  def reject
    respond_to_transition(:reject, note: params[:reason], notice: t(".rejected"))
  end

  def revise
    respond_to_transition(:request_revision, note: params[:note], notice: t(".revision_requested"))
  end

  private
    def set_quote_request
      @quote_request = Current.store.quote_requests.includes(:items, :customer).find_by!(public_token: params[:token])
    end

    def respond_to_transition(event, notice:, note: nil)
      Quotes::TransitionService.call(@quote_request, event, actor: "buyer", note: note)
      redirect_to storefront_quote_path(@quote_request.public_token), notice: notice
    rescue Quotes::InvalidTransition
      redirect_to storefront_quote_path(@quote_request.public_token), alert: t("storefront.quotes.not_available")
    end
end
