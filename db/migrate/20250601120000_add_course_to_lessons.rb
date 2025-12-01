class AddCourseToLessons < ActiveRecord::Migration[8.0]
  def up
    return if column_exists?(:lessons, :course_id)

    add_reference :lessons, :course, null: true, foreign_key: true, index: true

    # Backfill from chapters when available
    execute <<~SQL.squish
      UPDATE lessons
      SET course_id = chapters.course_id
      FROM chapters
      WHERE lessons.chapter_id = chapters.id AND lessons.course_id IS NULL
    SQL

    null_count = select_value("SELECT COUNT(*) FROM lessons WHERE course_id IS NULL").to_i
    change_column_null :lessons, :course_id, false if null_count.zero?
  end

  def down
    remove_reference :lessons, :course, foreign_key: true if column_exists?(:lessons, :course_id)
  end
end
