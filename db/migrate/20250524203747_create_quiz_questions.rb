class CreateQuizQuestions < ActiveRecord::Migration[8.0]
  def change
    create_table :quiz_questions do |t|
      t.references :quiz, null: false, foreign_key: true
      t.text :question, null: false
      t.text :correct_answer, null: false
      t.text :explanation
      t.integer :points, default: 1
      t.string :question_type, default: 'multiple_choice'
      t.json :options

      t.timestamps
    end
  end
end 