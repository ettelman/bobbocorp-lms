class UserActivity < ApplicationRecord
  belongs_to :user
  
  # Store activity data as JSON
  store_accessor :data
  
  # Validations
  validates :description, presence: true
  
  # Scopes
  scope :recent, -> { order(created_at: :desc).limit(10) }
  
  # Create activity methods
  def self.create_activity(user, description, data = {})
    user.activities.create(
      description: description,
      data: data
    )
  end
  
  # Record lesson completion
  def self.record_lesson_completion(user, lesson)
    create_activity(user, "Completed the lesson \"#{lesson.title}\"", {
      lesson_id: lesson.id,
      chapter_id: lesson.chapter_id,
      course_id: lesson.course_id,
      action: 'lesson_completion'
    })
  end
  
  # Record chapter completion
  def self.record_chapter_completion(user, chapter)
    create_activity(user, "Completed the chapter \"#{chapter.title}\"", {
      chapter_id: chapter.id,
      course_id: chapter.course_id,
      action: 'chapter_completion'
    })
  end
  
  # Record course completion
  def self.record_course_completion(user, course)
    create_activity(user, "Completed the course \"#{course.title}\"", {
      course_id: course.id,
      action: 'course_completion'
    })
  end
  
  # Record enrollment
  def self.record_enrollment(user, course)
    create_activity(user, "Enrolled in the course \"#{course.title}\"", {
      course_id: course.id,
      action: 'enrollment'
    })
  end
  
  # Record achievement earned
  def self.record_achievement(user, achievement)
    create_activity(user, "Earned the achievement \"#{achievement.name}\"", {
      achievement_id: achievement.id,
      action: 'achievement',
      points: achievement.points
    })
  end
end
