module Admin
  class SettingsController < BaseController
    before_action :set_settings

    def edit
    end

    def update
      if @settings.update(settings_params)
        redirect_to edit_admin_settings_path, notice: "Site settings were updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    private

    def set_settings
      @settings = SiteSetting.current
    end

    def settings_params
      params.require(:site_setting).permit(
        :clinic_name, :tagline, :phone, :whatsapp, :email, :address,
        :opening_hours, :instagram, :facebook, :logo
      )
    end
  end
end
