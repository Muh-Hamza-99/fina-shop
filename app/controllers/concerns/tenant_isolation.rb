# Runs the rest of the request with the database scoped to Current.store (see Tenant).
# Include after whatever sets Current.store, so its before_action runs first.
module TenantIsolation
  extend ActiveSupport::Concern

  included do
    around_action :isolate_tenant
  end

  private
    def isolate_tenant(&)
      Tenant.with(Current.store, &)
    end
end
