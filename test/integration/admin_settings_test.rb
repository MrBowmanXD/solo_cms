require "test_helper"

class AdminSettingsTest < ActionDispatch::IntegrationTest
  setup { sign_in_as users(:one) }

  test "renders the settings form" do
    get edit_admin_settings_path

    assert_response :success
    assert_select "h1", text: "Ajustes del sitio"
  end

  test "updates the clinic settings" do
    patch admin_settings_path, params: {
      site_setting: {
        clinic_name: "Clínica Norte",
        phone: "+34 600 111 222",
        whatsapp: "+34 600 111 222",
        address: "Calle Nueva 1"
      }
    }

    assert_redirected_to edit_admin_settings_path
    settings = SiteSetting.current
    assert_equal "Clínica Norte", settings.clinic_name
    assert_equal "https://wa.me/34600111222", settings.whatsapp_link
  end
end
