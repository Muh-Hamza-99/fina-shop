# Signs a visitor into the demo store's admin from the landing page's signed link.
class Admin::DemoSessionsController < Admin::BaseController
  allow_unauthenticated_access

  def show
    if (user = Demo.user_for(params[:token]))
      start_new_session_for user
      redirect_to admin_root_path, notice: t(".welcome")
    else
      redirect_to new_admin_session_path, alert: t(".expired")
    end
  end
end
