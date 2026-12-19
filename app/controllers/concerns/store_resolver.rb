# Sets Current.store from the storefront host; unknown hosts are a 404.
module StoreResolver
  extend ActiveSupport::Concern

  included do
    before_action :resolve_store
  end

  private
    def resolve_store
      Current.store = Store.find_by_host(request.host) or raise ActiveRecord::RecordNotFound
      # A custom domain stops working when the plan no longer includes it; send buyers to the store's own address.
      if request.host == Current.store.custom_domain && !PlanPolicy.new(Current.store).custom_domain?
        redirect_to "#{request.protocol}#{Hosts.store_host(Current.store)}#{request.port_string}#{request.fullpath}", allow_other_host: true
      end
    end
end
