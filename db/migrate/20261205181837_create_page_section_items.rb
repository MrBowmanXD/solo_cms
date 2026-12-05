class CreatePageSectionItems < ActiveRecord::Migration[8.1]
  def change
    create_table :page_section_items do |t|
      t.references :page_section, null: false, foreign_key: true
      t.integer :position, null: false, default: 0
      t.string :icon
      t.string :title
      t.string :subtitle
      t.text :body

      t.timestamps
    end
    add_index :page_section_items, [ :page_section_id, :position ]
  end
end
