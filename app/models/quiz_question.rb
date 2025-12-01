class QuizQuestion < ApplicationRecord
  belongs_to :quiz
  
  validates :question, presence: true
  validates :correct_answer, presence: true
  validates :points, numericality: { greater_than: 0 }
  validates :question_type, inclusion: { in: %w[multiple_choice true_false short_answer] }
  
  # Validate options format based on question type
  validate :validate_options_format
  
  private
  
  def validate_options_format
    return if options.nil?
    
    case question_type
    when 'multiple_choice'
      unless options.is_a?(Array) && options.length >= 2
        errors.add(:options, 'must have at least 2 choices for multiple choice questions')
      end
    when 'true_false'
      unless options == ['True', 'False']
        errors.add(:options, 'must be exactly ["True", "False"] for true/false questions')
      end
    when 'short_answer'
      if options.present?
        errors.add(:options, 'should be empty for short answer questions')
      end
    end
  end
end 