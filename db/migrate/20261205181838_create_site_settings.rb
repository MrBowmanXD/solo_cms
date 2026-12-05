class CreateSiteSettings < ActiveRecord::Migration[8.1]
  def change
    create_table :site_settings do |t|
      t.string :clinic_name
      t.string :tagline
      t.string :phone
      t.string :whatsapp
      t.string :email
      t.string :address
      t.string :opening_hours
      t.string :instagram
      t.string :facebook

      t.timestamps
    end
  end
end
