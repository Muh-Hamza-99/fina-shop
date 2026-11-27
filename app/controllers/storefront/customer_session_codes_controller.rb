# Step 2 of buyer sign-in: enter the 6-digit code.
class Storefront::CustomerSessionCodesController < Storefront::BaseController
  rate_limit to: 20, within: 10.minutes, only: :create,
    with: -> { redirect_to new_storefront_session_path, alert: t("storefront.customer_sessions.create.too_many_requests") }

  before_action :require_pending_phone

  def new
  end

  def create
    result = Auth::PhoneOtpService.verify(store: Current.store, phone: session[:otp_phone], code: params[:code])

    if result.success?
      session.delete(:otp_phone)
      start_customer_session(result.customer)
      redirect_to session.delete(:customer_return_to) || storefront_account_path, notice: t(".signed_in")
    elsif result.error == :wrong_code
      flash.now[:alert] = t(".wrong_code")
      render :new, status: :unprocessable_entity
    else
      alert = { expired: t(".expired"), too_many_attempts: t(".too_many_attempts"), invalid_phone: t(".expired") }.fetch(result.error)
      redirect_to new_storefront_session_path, alert: alert
    end
  end

  private
    def require_pending_phone
      redirect_to new_storefront_session_path unless session[:otp_phone]
    end
end
