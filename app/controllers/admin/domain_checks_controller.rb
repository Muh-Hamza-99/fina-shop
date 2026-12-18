# DNS status of the store's custom domain, lazy-loaded into store settings.
class Admin::DomainChecksController < Admin::BaseController
  def show
    @domain = Current.store.custom_domain
    @status = Domains::DnsCheck.call(@domain) if @domain
  end
end
