class AddNavigationToPages < ActiveRecord::Migration[8.1]
  def change
    add_column :pages, :nav_order, :integer, null: false, default: 0
    add_column :pages, :show_in_navigation, :boolean, null: false, default: true
  end
end
