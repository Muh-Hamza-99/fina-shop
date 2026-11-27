class Storefront::CartsController < Storefront::BaseController
  def show
    @pricing = quote_cart.pricing
  end
end
