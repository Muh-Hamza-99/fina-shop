# Apple Pay domain verification file (from the Moyasar dashboard), served on store hosts.
class Storefront::ApplePayDomainsController < ActionController::Base
  def show
    association = Payments.setting(:moyasar, :apple_pay_domain_association)
    association.present? ? render(plain: association) : head(:not_found)
  end
end
