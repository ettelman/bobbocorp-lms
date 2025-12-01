class Achievement < ApplicationRecord
  # Associations
  has_many :user_achievements, dependent: :destroy
  has_many :users, through: :user_achievements
  
  # Validations
  validates :name, presence: true, uniqueness: true
  validates :description, presence: true
  validates :points, numericality: { greater_than_or_equal_to: 0 }
  
  # Categories
  CATEGORIES = {
    course: 'Course',
    chapter: 'Chapter',
    lesson: 'Lesson',
    enrollment: 'Enrollment',
    special: 'Special'
  }
  
  # Award achievement to user
  def award_to(user)
    return if user.achievements.include?(self)
    
    # Create user achievement record
    user_achievement = user.user_achievements.create(
      achievement: self,
      earned_at: Time.current
    )
    
    # Add points to user
    user.add_points(self.points)
    
    # Record activity
    UserActivity.record_achievement(user, self)
    
    user_achievement
  end
  
  # Check if a user has this achievement
  def earned_by?(user)
    user.achievements.include?(self)
  end
end
