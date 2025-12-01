class QuizAttempt < ApplicationRecord
  belongs_to :quiz
  belongs_to :enrollment
  
  validates :answers, presence: true, if: :completed_at?
  validates :score, numericality: { 
    only_integer: true,
    greater_than_or_equal_to: 0,
    allow_nil: true
  }
  
  before_save :calculate_score, if: :answers_changed?
  
  def complete!
    return if completed_at.present?
    
    calculate_score
    self.completed_at = Time.current
    self.passed = quiz.passing_score?(score)
    save!
  end
  
  private
  
  def calculate_score
    return if answers.blank?
    
    total = 0
    quiz.quiz_questions.each_with_index do |question, index|
      answer = answers[index.to_s]
      next if answer.blank?
      
      # For short answer questions, do case-insensitive comparison
      if question.question_type == 'short_answer'
        total += question.points if answer.downcase.strip == question.correct_answer.downcase.strip
      else
        total += question.points if answer == question.correct_answer
      end
    end
    
    self.score = total
  end
end 
