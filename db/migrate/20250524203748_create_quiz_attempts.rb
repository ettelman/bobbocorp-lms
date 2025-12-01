class CreateQuizAttempts < ActiveRecord::Migration[8.0]
  def change
    create_table :quiz_attempts do |t|
      t.references :quiz, null: false, foreign_key: true
      t.references :enrollment, null: false, foreign_key: true
      t.integer :score
      t.boolean :passed, default: false
      t.json :answers
      t.datetime :completed_at

      t.timestamps
    end

    add_index :quiz_attempts, [:quiz_id, :enrollment_id]
  end
end 