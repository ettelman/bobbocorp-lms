class UserAchievement < ApplicationRecord
  belongs_to :user
  belongs_to :achievement
  
  # Validations
  validates :user_id, uniqueness: { scope: :achievement_id, message: "already has this achievement" }
  
  # Set earned_at timestamp before create
  before_create :set_earned_at
  
  # Scopes
  scope :recent, -> { order(earned_at: :desc) }
  
  private
  
  def set_earned_at
    self.earned_at ||= Time.current
  end
end
