class AddAdminFlagToUsers < ActiveRecord::Migration[8.0]
  def change
    # Skip adding the column if it already exists
    unless column_exists?(:users, :admin)
      add_column :users, :admin, :boolean, default: false, null: false
    else
      # If the column exists but we want to ensure it's not null
      # First update any NULL values to false
      execute("UPDATE users SET admin = false WHERE admin IS NULL")
      # Then add the NOT NULL constraint
      change_column_null :users, :admin, false
    end
  end
end
