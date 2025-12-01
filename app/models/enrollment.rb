class Enrollment < ApplicationRecord
  # Associations
  belongs_to :user
  belongs_to :course
  has_many :progresses, through: :user
  has_many :completed_lessons, dependent: :destroy
  has_many :completed_lesson_records, through: :completed_lessons, source: :lesson

  # Enum for enrollment status
  enum :status, { active: 0, dropped: 1, completed: 2 }

  # Validations
  validates :user, presence: true
  validates :course, presence: true
  validates :user_id, presence: true
  validates :course_id, presence: true
  validates :user_id, uniqueness: { scope: :course_id, message: "is already enrolled in this course" }
  validate :prevent_accidental_unenrollment, on: :update, if: :status_changed?

  # Callbacks
  before_validation :set_default_status
  after_create :create_progress_records
  after_create :record_enrollment_activity
  after_create :check_enrollment_achievements
  after_update :check_completed_status_change, if: -> { saved_change_to_status? && completed? }

  def completed_lesson?(lesson)
    CompletedLesson.completed?(self, lesson)
  end

  def mark_lesson_completed(lesson)
    completed = CompletedLesson.mark_completed(self, lesson)
    
    # If this was a new completion, record it in the user's activity
    if completed&.was_new_record?
      user.record_lesson_completion(lesson)
      
      # Check if this lesson completion also completed the chapter
      check_chapter_completion(lesson.chapter)
      
      # Check if the course is now completed
      check_course_completion
    end
    
    # Return true if this was a new record (newly completed)
    completed&.was_new_record?
  end

  # Safely mark an enrollment as completed
  def mark_as_completed
    # Only update if currently active
    if active?
      # Use update_column to bypass callbacks
      update_column(:status, Enrollment.statuses[:completed])
      Rails.logger.info "Enrollment ##{id} for user ##{user_id} in course ##{course_id} marked as completed"
      
      # Award course completion points and record activity
      user.award_course_completion(course)
      
      true
    else
      Rails.logger.info "Could not mark enrollment ##{id} as completed because it's not active (current status: #{status})"
      false
    end
  end

  # Calculate completion percentage for this enrollment
  def completion_percentage
    total_lessons = course.lessons.count
    return 0 if total_lessons == 0
    
    completed = completed_lessons.count
    percentage = ((completed.to_f / total_lessons) * 100).round
    
    # Log the calculation for debugging
    Rails.logger.debug "Enrollment ##{id}: #{completed}/#{total_lessons} lessons completed (#{percentage}%)"
    
    percentage
  end

  # Check if this enrollment provides access to course content
  def valid_for_access?
    active? || completed?
  end

  private

  def set_default_status
    self.status ||= :active
  end

  def create_progress_records
    course.lessons.each do |lesson|
      # Only create progress if it doesn't already exist for this user and lesson
      unless Progress.exists?(user_id: user.id, lesson_id: lesson.id)
        user.progresses.create(lesson: lesson, completed: false)
      end
    end
  end
  
  # Record enrollment activity
  def record_enrollment_activity
    UserActivity.record_enrollment(user, course)
  end
  
  # Check for enrollment-related achievements
  def check_enrollment_achievements
    # Check for "Course Explorer" achievement (first enrollment)
    if user.enrollments.count == 1
      achievement = Achievement.find_by(name: 'Course Explorer')
      achievement&.award_to(user)
    end
    
    # Check for "Learning Enthusiast" achievement (5 enrollments)
    if user.enrollments.count == 5
      achievement = Achievement.find_by(name: 'Learning Enthusiast')
      achievement&.award_to(user)
    end
  end
  
  # Check if the chapter is completed when a lesson is completed
  def check_chapter_completion(chapter)
    return unless chapter
    
    total_lessons = chapter.lessons.count
    completed_count = chapter.lessons
      .joins(:completed_lessons)
      .where(completed_lessons: { enrollment_id: id })
      .count
    
    if completed_count == total_lessons
      # Chapter is complete, award points
      user.award_chapter_completion(chapter)
    end
  end
  
  # Check if the entire course is completed
  def check_course_completion
    total_lessons = course.lessons.count
    return if total_lessons == 0
    
    completed_count = completed_lessons.count
    
    if completed_count == total_lessons && !completed?
      # All lessons are completed, mark the enrollment as completed
      mark_as_completed
    end
  end
  
  # Check for status change to completed
  def check_completed_status_change
    # If status changed to completed, award course completion
    user.award_course_completion(course)
  end

  # Prevent accidentally changing status from active to dropped
  def prevent_accidental_unenrollment
    if status_was == 'active' && status == 'dropped' && !@allow_unenrollment
      errors.add(:status, "cannot be changed from active to dropped without explicit unenrollment")
    end
  end
  
  # Add a method to safely unenroll
  def self.unenroll(enrollment)
    enrollment.instance_variable_set(:@allow_unenrollment, true)
    enrollment.update(status: :dropped)
  end
end
