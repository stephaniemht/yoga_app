class CreatePageTexts < ActiveRecord::Migration[7.2]
  def change
    create_table :page_texts do |t|
      t.string :key
      t.text :content

      t.timestamps
    end
    add_index :page_texts, :key, unique: true
  end
end
