# The merchant's quote for a request: preview totals, or send.
class Admin::QuotesController < Admin::BaseController
  def create
    @quote_request = Current.store.quote_requests.includes(:customer, :items, events: :user).find_by!(reference_code: params[:quote_request_id])
    @result = Quotes::SendQuoteService.call(quote_request: @quote_request, user: Current.user,
      params: quote_params, preview: params[:preview].present?)

    if @result.sent
      redirect_to admin_quote_request_path(@quote_request), notice: t(".sent")
    else
      status = @result.errors.any? ? :unprocessable_entity : :ok
      respond_to do |format|
        # Turbo ignores 200 HTML replies to form posts, so previews update the form in place.
        format.turbo_stream do
          streams = [ turbo_stream.replace("quote_form", partial: "admin/quote_requests/quote_form",
            locals: { quote_request: @quote_request, result: @result, submitted: params[:quote] || {} }) ]
          streams << turbo_stream.toast(t(".fix_errors"), type: :alert) if @result.errors.any?
          render turbo_stream: streams, status: status
        end
        format.html do
          flash.now[:alert] = t(".fix_errors") if @result.errors.any?
          render "admin/quote_requests/show", status: status
        end
      end
    end
  end

  private
    def quote_params
      item_ids = @quote_request.items.map { |item| item.id.to_s }
      params.fetch(:quote, {}).permit(:shipping, :discount, :valid_until, :message, items: item_ids.index_with { %i[quantity unit_price] })
    end
end
