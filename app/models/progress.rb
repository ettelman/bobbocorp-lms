class Progress < ApplicationRecord
  # Associations
  belongs_to :user
  belongs_to :lesson

  # Validations
  validates :user, presence: true
  validates :lesson, presence: true
  validates :user_id, uniqueness: { scope: :lesson_id, message: "already has progress for this lesson" }

  # Callbacks
  before_save :set_completed_at, if: :completed_changed?

  private

  def set_completed_at
    self.completed_at = completed ? Time.current : nil
  end
end
