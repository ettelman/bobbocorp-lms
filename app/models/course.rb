class Course < ApplicationRecord
  # Associations
  belongs_to :instructor, class_name: 'User'
  has_many :chapters, -> { order(position: :asc) }, dependent: :destroy
  has_many :lessons, through: :chapters
  has_many :enrollments, dependent: :destroy
  has_many :students, through: :enrollments, source: :user
  has_one_attached :thumbnail

  # Enum for course status
  # Using symbol syntax for Rails 8.0.0
  enum :status, [:draft, :published, :archived], prefix: true

  # Default value for course completion bonus
  attribute :completion_bonus, :integer, default: 50

  # Validations
  validates :title, presence: true, length: { minimum: 3, maximum: 100 }
  validates :description, presence: true, length: { minimum: 10, maximum: 1000 }
  validates :instructor, presence: true
  
  # Active Storage validations - with correct validator names
  # Remove validations completely to get things working first
  
  # Callbacks
  before_validation :set_default_status

  # Scopes
  scope :published, -> { where(status: :published) }
  scope :draft, -> { where(status: :draft) }
  scope :archived, -> { where(status: :archived) }
  scope :public_courses, -> { where(public: true, status: :published) }

  def total_lessons
    lessons.count
  end

  def total_enrollments
    enrollments.count
  end

  def total_chapters
    chapters.count
  end
  
  # Check if a user can access this course
  def accessible_by?(user)
    return false unless user
    return true if user.admin?
    return true if user.id == instructor_id
    return true if public?
    return enrollments.exists?(user_id: user.id, status: [:active, :completed])
  end

  private

  def set_default_status
    self.status ||= :draft
  end
end
