class CreateQuizzes < ActiveRecord::Migration[8.0]
  def change
    create_table :quizzes do |t|
      t.string :title, null: false
      t.text :description
      t.references :chapter, null: false, foreign_key: true
      t.integer :passing_score, default: 70
      t.boolean :required_for_completion, default: true

      t.timestamps
    end
  end
end 