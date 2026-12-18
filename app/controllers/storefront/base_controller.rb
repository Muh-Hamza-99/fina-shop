# Buyer-facing storefront on <slug>.<root domain> or a store's custom domain.
class Storefront::BaseController < ApplicationController
  include StoreResolver
  include TenantIsolation
  include CustomerAuthentication
  include VisitTracking

  layout "storefront"

  helper_method :visible_categories, :quote_cart, :theme_preview?

  after_action :allow_theme_preview_framing, if: :theme_preview?

  private
    # The admin theme customizer shows the storefront in an iframe on the admin host.
    def theme_preview? = params[:theme_preview].present?

    def allow_theme_preview_framing
      response.headers.delete("X-Frame-Options")
      response.headers["Content-Security-Policy"] = "frame-ancestors #{admin_origin}"
    end

    def admin_origin = "#{request.protocol}#{Hosts.admin_host}#{request.port_string}"
    helper_method :admin_origin

    def quote_cart
      @quote_cart ||= QuoteCart.new(session, Current.store)
    end

    # Main categories shown in the store's navigation.
    def visible_categories
      @visible_categories ||= Current.store.categories.roots.ordered.where(active: true)
    end

    def visible_products
      Current.store.products.visible.includes(:category, :price_tiers, images_attachments: :blob)
    end
end
