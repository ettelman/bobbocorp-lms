class CreateCourses < ActiveRecord::Migration[8.0]
  def change
    create_table :courses do |t|
      t.string :title
      t.text :description
      t.references :instructor, null: false, foreign_key: { to_table: :users }
      t.integer :status, default: 0

      t.timestamps
    end

    # Chapters table is created just before this migration, so add the FK once both tables exist.
    add_foreign_key :chapters, :courses
  end
end
