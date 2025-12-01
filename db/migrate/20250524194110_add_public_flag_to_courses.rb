class AddPublicFlagToCourses < ActiveRecord::Migration[8.0]
  def change
    add_column :courses, :public, :boolean, default: false, null: false
  end
end
