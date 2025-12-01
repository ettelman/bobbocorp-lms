class AddPointsToChapters < ActiveRecord::Migration[8.0]
  def change
    add_column :chapters, :points, :integer, default: 10, null: false
  end
end
