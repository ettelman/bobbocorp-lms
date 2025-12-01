class AddMarkdownContentToLessons < ActiveRecord::Migration[8.0]
  def change
    add_column :lessons, :markdown_content, :text
  end
end
