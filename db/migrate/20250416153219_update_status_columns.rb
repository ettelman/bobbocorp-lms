class UpdateStatusColumns < ActiveRecord::Migration[7.1]
  def change
    change_column_default :courses, :status, 0
    change_column_null :courses, :status, false

    change_column_default :enrollments, :status, 0
    change_column_null :enrollments, :status, false
  end
end
