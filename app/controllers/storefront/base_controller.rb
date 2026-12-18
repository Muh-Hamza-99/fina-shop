# Buyer-facing storefront on <slug>.<root domain> or a store's custom domain.
class Storefront::BaseController < ApplicationController
  include StoreResolver
  include CustomerAuthentication
  include VisitTracking

  layout "storefront"

  helper_method :visible_categories, :quote_cart

  private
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
