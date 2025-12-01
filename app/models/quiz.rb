class Quiz < ApplicationRecord
  belongs_to :chapter
  has_many :quiz_questions, dependent: :destroy
  has_many :quiz_attempts, dependent: :destroy
  
  validates :title, presence: true
  validates :passing_score, numericality: { 
    only_integer: true,
    greater_than_or_equal_to: 0,
    less_than_or_equal_to: 100
  }
  
  # Check if a student has passed this quiz
  def passed_by?(enrollment)
    quiz_attempts.where(enrollment: enrollment, passed: true).exists?
  end
  
  # Get the best score for a student
  def best_score_for(enrollment)
    quiz_attempts.where(enrollment: enrollment).maximum(:score) || 0
  end
  
  # Calculate total possible points for this quiz
  def total_points
    quiz_questions.sum(:points)
  end
  
  # Check if a score meets the passing threshold
  def passing_score?(score)
    return false if score.nil?
    (score.to_f / total_points * 100).round >= passing_score
  end
end 