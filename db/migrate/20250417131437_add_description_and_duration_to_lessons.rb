class AddDescriptionAndDurationToLessons < ActiveRecord::Migration[8.0]
  def change
    add_column :lessons, :description, :text unless column_exists?(:lessons, :description)
    add_column :lessons, :duration, :integer unless column_exists?(:lessons, :duration)
  end
end
