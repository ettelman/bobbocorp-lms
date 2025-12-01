class Lesson < ApplicationRecord
  # Associations
  belongs_to :chapter
  belongs_to :course
  has_rich_text :content # Keep for backward compatibility
  has_many :progresses, dependent: :destroy
  has_many :completions, -> { where(completed: true) }, class_name: 'Progress'
  has_many :completed_lessons, dependent: :destroy
  has_many :completing_enrollments, through: :completed_lessons, source: :enrollment

  # Validations
  validates :title, presence: true, length: { minimum: 3, maximum: 100 }
  validates :course, presence: true
  validates :position, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }, if: -> { chapter.present? }
  validates :duration, numericality: { only_integer: true, greater_than: 0, allow_nil: true }
  validates :description, length: { maximum: 500 }, allow_blank: true

  # Scopes
  default_scope { order(position: :asc) }
  
  # Callbacks
  before_validation :set_default_position, if: -> { chapter.present? }

  # Get the Markdown content for this lesson, falling back to converting rich text if needed
  def markdown_content
    # Return the stored markdown_content if present
    return self[:markdown_content] if self[:markdown_content].present?
    
    # Fall back to converting from rich text if available
    if content&.body.present?
      convert_rich_text_to_markdown
    else
      # Return empty string for new lessons
      ""
    end
  end

  # Set the Markdown content
  def markdown_content=(text)
    self[:markdown_content] = text
  end

  # Debug raw attribute value
  def raw_markdown
    self[:markdown_content]
  end

  def completed_by?(enrollment)
    return false unless enrollment

    CompletedLesson.completed?(enrollment, self)
  end

  private

  # Convert rich text content to Markdown as a fallback
  def convert_rich_text_to_markdown
    return "" unless content&.body.present?
    
    # Just get the text for now - in a real implementation, you'd want 
    # a proper HTML to Markdown converter
    content.body.to_plain_text
  end

  def set_default_position
    self.position ||= chapter.lessons.maximum(:position).to_i + 1 if chapter
  end
end
