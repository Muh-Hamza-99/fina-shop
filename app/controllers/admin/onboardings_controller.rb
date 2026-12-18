# Three-step setup wizard after signup: business identity, catalog, channels.
class Admin::OnboardingsController < Admin::BaseController
  STEPS = {
    "business" => %i[ name_ar name_en description_ar description_en unified_number_700 cr_number vat_number
                      region city district street building_number postal_code ],
    "catalog" => [],
    "channels" => %i[ email phone whatsapp_phone website show_prices_default show_stock_default ]
  }.freeze

  before_action :set_step

  def show
    @store = Current.store
  end

  def update
    @store = Current.store
    if @step == "catalog" || @store.update(params.expect(store: STEPS.fetch(@step)))
      next_step = STEPS.keys[STEPS.keys.index(@step) + 1]
      if next_step
        redirect_to admin_onboarding_path(step: next_step)
      else
        @store.update!(onboarding_completed_at: Time.current)
        redirect_to admin_root_path, notice: t(".completed")
      end
    else
      render :show, status: :unprocessable_entity
    end
  end

  private
    def set_step
      @step = params[:step].presence_in(STEPS.keys) || "business"
    end
end
