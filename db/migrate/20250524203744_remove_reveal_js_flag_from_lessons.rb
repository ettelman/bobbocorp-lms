class RemoveRevealJsFlagFromLessons < ActiveRecord::Migration[8.0]
  def change
    remove_column :lessons, :use_reveal_js, :boolean if column_exists?(:lessons, :use_reveal_js)
  end
end 
