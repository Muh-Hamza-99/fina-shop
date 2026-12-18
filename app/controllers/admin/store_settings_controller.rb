class Admin::StoreSettingsController < Admin::BaseController
  FIELDS = %i[ name_ar name_en description_ar description_en unified_number_700 cr_number vat_number
               region city district street building_number postal_code
               email phone whatsapp_phone website show_prices_default show_stock_default zatca_enabled custom_domain whatsapp_phone_number_id
               accept_bank_transfer accept_cod bank_name bank_account_name iban ].freeze

  def show
    @store = Current.store
  end

  def update
    @store = Current.store
    if @store.update(params.expect(store: FIELDS))
      redirect_to admin_store_settings_path, notice: t(".saved")
    else
      render :show, status: :unprocessable_entity
    end
  end
end
