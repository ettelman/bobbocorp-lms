class CompletedLesson < ApplicationRecord
  belongs_to :enrollment
  belongs_to :lesson
  has_one :user, through: :enrollment
  has_one :chapter, through: :lesson

  validates :enrollment_id, uniqueness: { scope: :lesson_id, message: 'has already completed this lesson' }
  attr_reader :was_new_record
  
  def self.mark_completed(enrollment, lesson)
    completed_lesson = find_or_initialize_by(enrollment: enrollment, lesson: lesson)
    completed_lesson.instance_variable_set(:@was_new_record, completed_lesson.new_record?)
    completed_lesson.save
    completed_lesson
  end
  
  def self.completed?(enrollment, lesson)
    exists?(enrollment: enrollment, lesson: lesson)
  end
  
  def was_new_record?
    @was_new_record || false
  end
end 
