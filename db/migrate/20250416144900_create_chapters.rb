class CreateChapters < ActiveRecord::Migration[7.1]
  def change
    create_table :chapters do |t|
      t.string :title, null: false
      t.text :description, null: false
      t.integer :position, null: false, default: 0
      t.references :course, null: false, index: true

      t.timestamps
    end
    add_index :chapters, [:course_id, :position], unique: true
  end
end 
