class AddChapterIdToLessons < ActiveRecord::Migration[8.0]
  def change
    unless column_exists?(:lessons, :chapter_id)
      add_reference :lessons, :chapter, null: true, foreign_key: true
    end
  end
end
