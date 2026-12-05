class CreatePageSections < ActiveRecord::Migration[8.1]
  def change
    create_table :page_sections do |t|
      t.references :page, null: false, foreign_key: true
      t.string :kind, null: false, default: "rich_text"
      t.integer :position, null: false, default: 0
      t.string :eyebrow
      t.string :title
      t.text :subtitle
      t.string :cta_label
      t.string :cta_url

      t.timestamps
    end
    add_index :page_sections, [ :page_id, :position ]
  end
end
