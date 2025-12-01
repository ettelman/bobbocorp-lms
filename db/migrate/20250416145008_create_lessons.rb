class CreateLessons < ActiveRecord::Migration[8.0]
  def change
    create_table :lessons do |t|
      t.string :title, null: false
      t.text :description, null: false
      t.integer :position, null: false, default: 0
      t.integer :duration
      t.references :chapter, null: false, foreign_key: true

      t.timestamps
    end
    add_index :lessons, [:chapter_id, :position], unique: true
  end
end
