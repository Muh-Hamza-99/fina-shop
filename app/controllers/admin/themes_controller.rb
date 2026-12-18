class Admin::ThemesController < Admin::BaseController
  def show
    @store = Current.store
  end

  def update
    @store = Current.store
    theme_params = params.expect(store: [ :logo, :hero_image, :remove_logo, :remove_hero_image, theme: StoreTheme.attribute_keys ])
    @store.theme = theme_params.fetch(:theme, {})
    @store.assign_attributes(theme_params.slice(:logo, :hero_image))

    if @store.save
      @store.logo.purge_later if theme_params[:remove_logo] == "1" && theme_params[:logo].blank?
      @store.hero_image.purge_later if theme_params[:remove_hero_image] == "1" && theme_params[:hero_image].blank?
      redirect_to admin_theme_path, notice: t(".saved")
    else
      render :show, status: :unprocessable_entity
    end
  end
end
