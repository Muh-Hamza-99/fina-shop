class Storefront::AccountsController < Storefront::BaseController
  before_action :require_customer

  def show
  end

  def update
    if Current.customer.update(params.expect(customer: %i[ name company_name email vat_number city ]))
      redirect_to storefront_account_path, notice: t(".updated")
    else
      render :show, status: :unprocessable_entity
    end
  end
end
