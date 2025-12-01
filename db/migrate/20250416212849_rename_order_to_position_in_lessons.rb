class RenameOrderToPositionInLessons < ActiveRecord::Migration[8.0]
  def change
    if column_exists?(:lessons, :order) && !column_exists?(:lessons, :position)
      rename_column :lessons, :order, :position
    end
  end
end
