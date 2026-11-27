# Buyer sessions on a storefront: a signed, host-only cookie holding the customer id,
# always resolved within Current.store.
module CustomerAuthentication
  extend ActiveSupport::Concern

  SESSION_LENGTH = 30.days

  included do
    before_action :resume_customer_session
    helper_method :customer_signed_in?
  end

  private
    def resume_customer_session
      Current.customer = Current.store.customers.find_by(id: cookies.signed[:customer_id]) if cookies.signed[:customer_id]
    end

    def customer_signed_in? = Current.customer.present?

    def require_customer
      redirect_to new_storefront_session_path(return_to: request.fullpath) unless customer_signed_in?
    end

    def start_customer_session(customer)
      Current.customer = customer
      cookies.signed[:customer_id] = { value: customer.id, expires: SESSION_LENGTH, httponly: true, same_site: :lax }
    end

    def end_customer_session
      Current.customer = nil
      cookies.delete(:customer_id)
    end

    # Only same-site relative paths, so return_to can't redirect elsewhere.
    def safe_return_to(path)
      path.to_s.start_with?("/") && !path.to_s.start_with?("//") ? path : nil
    end
end
