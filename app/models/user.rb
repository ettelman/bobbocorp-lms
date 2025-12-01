class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  # Active Storage
  has_one_attached :avatar

  # Associations
  has_many :courses, foreign_key: :instructor_id, dependent: :destroy
  has_many :enrollments, dependent: :destroy
  has_many :enrolled_courses, through: :enrollments, source: :course
  has_many :progresses, dependent: :destroy
  has_many :completed_lessons, through: :progresses, source: :lesson
  has_many :instructor_courses, class_name: 'Course', foreign_key: 'instructor_id'
  # Add new associations
  has_many :activities, class_name: 'UserActivity', dependent: :destroy
  has_many :user_achievements, dependent: :destroy
  has_many :achievements, through: :user_achievements

  # Validations
  validates :email, presence: true, uniqueness: true
  validates :password, presence: true, length: { minimum: 6 }, if: :password_required?
  validates :avatar, content_type: ['image/png', 'image/jpeg', 'image/gif'], 
                     size: { less_than: 5.megabytes },
                     allow_nil: true

  # If the admin column doesn't exist, add a migration with:
  # rails g migration AddAdminToUsers admin:boolean

  # Admin flag for administrators
  attribute :admin, :boolean, default: false
  attribute :points, :integer, default: 0

  def instructor?
    courses.any?
  end

  def student?
    enrollments.any?
  end

  def admin?
    admin == true
  end

  # Check if user is authorized to create courses
  def can_create_courses?
    admin? || true # Allow all users to create courses, or restrict to admins
  end

  # Check if user is enrolled in a specific course
  def enrolled_in?(course)
    enrollments.exists?(course: course)
  end

  # Check if user is the instructor of a specific course
  def instructor_of?(course)
    course.instructor_id == id
  end

  # Get active enrollments (not dropped)
  def active_enrollments
    enrollments.where(status: [:active, :completed])
  end

  # User account status
  def active?
    # By default, all users are considered active
    # This can be customized based on your requirements
    true
  end

  # Get user name or fallback to email
  def name
    if respond_to?(:read_attribute) && has_attribute?(:name) && read_attribute(:name).present?
      read_attribute(:name)
    else
      email.split('@').first
    end
  end
  
  # Add points to user
  def add_points(amount)
    return if amount <= 0
    
    # Log the points addition
    Rails.logger.info "Adding #{amount} points to user #{id}. Current: #{points}, New: #{points + amount}"
    
    # Update the points
    update(points: points + amount)
  end
  
  # Award points for completing a chapter
  def award_chapter_completion(chapter)
    return unless chapter
    
    # Log the award
    Rails.logger.info "Awarding chapter completion points for user #{id}, chapter #{chapter.id}, points: #{chapter.points}"
    
    # Award the points
    add_points(chapter.points)
    
    # Record activity
    UserActivity.record_chapter_completion(self, chapter)
    
    # Check for chapter-related achievements
    check_chapter_achievements
  end
  
  # Award points for completing a course
  def award_course_completion(course)
    return unless course
    
    # Log the award
    Rails.logger.info "Awarding course completion bonus for user #{id}, course #{course.id}, bonus: #{course.completion_bonus}"
    
    # Award the points
    add_points(course.completion_bonus)
    
    # Record activity
    UserActivity.record_course_completion(self, course)
    
    # Check for course-related achievements
    check_course_achievements
  end
  
  # Record lesson completion
  def record_lesson_completion(lesson)
    # Record activity
    UserActivity.record_lesson_completion(self, lesson)
    
    # Check for lesson-related achievements
    check_lesson_achievements
  end
  
  # Get recent activities
  def recent_activities
    activities.recent
  end
  
  # Count chapters that are 100% completed
  def completed_chapters_count
    count = 0
    
    enrolled_courses.includes(:chapters).each do |course|
      course.chapters.each do |chapter|
        # A chapter is complete if all its lessons are completed
        lesson_count = chapter.lessons.count
        next if lesson_count == 0
        
        completed_count = chapter.lessons
          .joins(:completed_lessons)
          .where(completed_lessons: { enrollment_id: enrollments.where(course: course).pluck(:id) })
          .distinct
          .count
          
        count += 1 if completed_count == lesson_count
      end
    end
    
    count
  end

  # Count the number of courses a user is enrolled in
  def enrolled_courses_count
    enrollments.count
  end
  
  # Check achievements related to courses
  def check_course_achievements
    completed_count = enrollments.where(status: :completed).count
    
    # First course completion achievement
    if completed_count >= 1
      achievement = Achievement.find_by(name: 'Course Graduate')
      achievement&.award_to(self)
    end
    
    # Complete 5 courses achievement
    if completed_count >= 5
      achievement = Achievement.find_by(name: 'Course Master')
      achievement&.award_to(self)
    end
    
    # Complete 10 courses achievement
    if completed_count >= 10
      achievement = Achievement.find_by(name: 'Course Expert')
      achievement&.award_to(self)
    end
  end
  
  # Check achievements related to chapters
  def check_chapter_achievements
    chapters_count = completed_chapters_count
    
    # First chapter completion achievement
    if chapters_count >= 1
      achievement = Achievement.find_by(name: 'Chapter Completer')
      achievement&.award_to(self)
    end
    
    # Complete 10 chapters achievement
    if chapters_count >= 10
      achievement = Achievement.find_by(name: 'Chapter Master')
      achievement&.award_to(self)
    end
  end
  
  # Check achievements related to lessons
  def check_lesson_achievements
    lessons_count = completed_lessons.count
    
    # First lesson completion achievement
    if lessons_count >= 1
      achievement = Achievement.find_by(name: 'First Step')
      achievement&.award_to(self)
    end
    
    # Complete 10 lessons achievement
    if lessons_count >= 10
      achievement = Achievement.find_by(name: 'Quick Learner')
      achievement&.award_to(self)
    end
    
    # Complete 50 lessons achievement
    if lessons_count >= 50
      achievement = Achievement.find_by(name: 'Dedicated Student')
      achievement&.award_to(self)
    end
  end

  private

  def password_required?
    !persisted? || !password.nil? || !password_confirmation.nil?
  end
end
