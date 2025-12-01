class Chapter < ApplicationRecord
  # Associations
  belongs_to :course
  has_many :lessons, -> { order(position: :asc) }, dependent: :destroy
  has_one :quiz, dependent: :destroy

  # Validations
  validates :title, presence: true, length: { minimum: 3, maximum: 100 }
  validates :description, presence: true, length: { minimum: 10, maximum: 1000 }
  validates :position, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :course, presence: true
  validates :points, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  # Scopes
  default_scope { order(position: :asc) }

  # Callbacks
  before_validation :set_default_position, on: :create
  before_validation :set_default_points
  
  # Calculate percentage of completion for a user
  def completion_percentage(user)
    return 0 unless user && lessons.any?
    
    completed_count = lessons.joins(:completed_lessons)
                             .where(completed_lessons: { enrollment_id: user.enrollments.where(course: course).pluck(:id) })
                             .count
    
    (completed_count.to_f / lessons.count * 100).round
  end

  def completed_by?(enrollment)
    return false unless enrollment
    
    # Check if all lessons are completed
    lessons_completed = lessons.all? { |lesson| lesson.completed_by?(enrollment) }
    
    # If there's a required quiz, check if it's passed
    if quiz&.required_for_completion?
      lessons_completed && quiz.passed_by?(enrollment)
    else
      lessons_completed
    end
  end

  private

  def set_default_position
    self.position ||= (course.chapters.maximum(:position) || 0) + 1
  end
  
  def set_default_points
    self.points ||= 10
  end
end 