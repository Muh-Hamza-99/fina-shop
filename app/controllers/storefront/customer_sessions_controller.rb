# Step 1 of buyer sign-in: enter a phone number and get a code.
class Storefront::CustomerSessionsController < Storefront::BaseController
  rate_limit to: 10, within: 10.minutes, only: :create,
    with: -> { redirect_to new_storefront_session_path, alert: t("storefront.customer_sessions.create.too_many_requests") }

  def new
    session[:customer_return_to] = safe_return_to(params[:return_to]) if params[:return_to]
  end

  def create
    result = Auth::PhoneOtpService.request(store: Current.store, phone: params[:phone])

    if result.success? || result.error == :too_soon
      session[:otp_phone] = result.phone
      notice = Rails.configuration.x.show_otp_codes && result.code ? t(".development_code", code: result.code) : t(".code_sent")
      redirect_to new_storefront_session_code_path, notice: notice
    else
      flash.now[:alert] = { invalid_phone: t(".invalid_phone"), too_many_requests: t(".too_many_requests"),
                              undeliverable: t(".undeliverable") }.fetch(result.error)
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    end_customer_session
    redirect_to storefront_root_path, notice: t(".signed_out"), status: :see_other
  end
end
