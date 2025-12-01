class RemoveVideoUrlFromChapters < ActiveRecord::Migration[8.0]
  def change
    remove_column :chapters, :video_url, :string
  end
end 