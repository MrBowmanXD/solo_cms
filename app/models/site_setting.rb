class SiteSetting < ApplicationRecord
  has_one_attached :logo

  def self.current
    first_or_create!
  end

  def display_name
    clinic_name.presence || "Clínica de Estética"
  end

  def whatsapp_link
    return if whatsapp.blank?

    "https://wa.me/#{whatsapp.gsub(/\D/, "")}"
  end

  def booking_url
    whatsapp_link.presence || "/pages/contacto"
  end
end
