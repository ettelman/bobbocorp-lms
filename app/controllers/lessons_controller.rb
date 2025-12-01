class LessonsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_course_and_chapter
  before_action :set_lesson, only: [:show, :edit, :update, :destroy, :complete]
  before_action :authorize_instructor!, only: [:new, :create, :edit, :update, :destroy]
  before_action :check_enrollment, only: [:show], unless: -> { current_user == @course.instructor }
  
  def index
    @lessons = @chapter.lessons.order(:position)
  end

  def show
    @enrollment = current_user.enrollments.find_by(course: @course)
    @is_completed = @enrollment ? @enrollment.completed_lesson?(@lesson) : false
    @next_lesson = @chapter.lessons.where("position > ?", @lesson.position).first
    @prev_lesson = @chapter.lessons.where("position < ?", @lesson.position).last
  end

  def new
    @lesson = @chapter.lessons.new
  end

  def create
    Rails.logger.debug "PARAMS: #{params.inspect}"
    Rails.logger.debug "Markdown content in params: #{params[:lesson][:markdown_content].inspect}"
    
    @lesson = @chapter.lessons.new(lesson_params.except(:markdown_content))
    @lesson.course = @course
    
    # Test direct attribute assignment for debugging
    if params[:lesson] && params[:lesson][:markdown_content].present?
      # Get the raw content
      raw_content = params[:lesson][:markdown_content].to_s.strip
      
      # Log it
      Rails.logger.debug "Raw markdown content from params: #{raw_content}"
      Rails.logger.debug "Content length: #{raw_content.length}"
      
      # Try direct attribute assignment
      @lesson[:markdown_content] = raw_content
      
      Rails.logger.debug "After direct assignment: #{@lesson[:markdown_content].inspect}"
    else
      Rails.logger.debug "No markdown_content in params or it's blank"
    end
    
    if @lesson.save
      # Try updating after save to verify DB works
      success = @lesson.update_column(:markdown_content, params[:lesson][:markdown_content].to_s) if params[:lesson][:markdown_content].present?
      Rails.logger.debug "Direct column update result: #{success.inspect}"
      
      # Verify what was saved
      @lesson.reload
      Rails.logger.debug "Final markdown_content: #{@lesson.markdown_content.inspect}"
      Rails.logger.debug "Raw column value: #{@lesson.raw_markdown.inspect}"
      
      redirect_to course_chapter_lesson_path(@course, @chapter, @lesson), notice: 'Lesson was successfully created.'
    else
      Rails.logger.debug "Lesson save failed. Errors: #{@lesson.errors.full_messages.inspect}"
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    Rails.logger.debug "EDITING LESSON #{@lesson.id}"
    Rails.logger.debug "Markdown content value: #{@lesson.markdown_content.inspect}"
    Rails.logger.debug "Raw column value: #{@lesson.raw_markdown.inspect}"
    Rails.logger.debug "All attributes: #{@lesson.attributes.inspect}"
  end

  def update
    Rails.logger.debug "Markdown content in params for update: #{params[:lesson][:markdown_content].inspect}"
    
    # Explicitly assign markdown content first
    if params[:lesson][:markdown_content].present?
      @lesson.markdown_content = params[:lesson][:markdown_content].strip
    end
    
    if @lesson.update(lesson_params)
      Rails.logger.debug "Lesson updated successfully. Markdown content: #{@lesson.reload.markdown_content.inspect}"
      redirect_to course_chapter_lesson_path(@course, @chapter, @lesson), notice: 'Lesson was successfully updated.'
    else
      Rails.logger.debug "Lesson update failed. Errors: #{@lesson.errors.full_messages.inspect}"
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @lesson.destroy
    redirect_to course_chapter_path(@course, @chapter), notice: 'Lesson was successfully deleted.'
  end

  def complete
    enrollment = current_user.enrollments.find_by(course: @course)
    
    if enrollment.nil?
      redirect_to course_path(@course), alert: "You must be enrolled in this course to complete lessons."
      return
    end
    
    if enrollment.completed?
      redirect_to course_chapter_lesson_path(@course, @chapter, @lesson), 
        notice: "You've already completed this course! You can still access all content, but new completions won't be tracked."
      return
    end
    
    if !enrollment.active?
      redirect_to course_path(@course), alert: "You must have an active enrollment to track progress in this course."
      return
    end
    
    # Try to mark the lesson as completed
    completed = enrollment.mark_lesson_completed(@lesson)
    
    if completed
      # Record activity - activity is now handled in the model
      
      # Check if this completion also completed the chapter
      chapter = @lesson.chapter
      chapter_lessons = chapter.lessons
      completed_count = chapter_lessons.joins(:completed_lessons)
        .where(completed_lessons: { enrollment_id: enrollment.id })
        .distinct
        .count
        
      if completed_count == chapter_lessons.count
        # Chapter was completed with this lesson
        flash[:notice] = "Lesson marked as completed! You've completed the entire chapter and earned #{chapter.points} points!"
      else
        flash[:notice] = "Lesson marked as completed!"
      end
    else
      flash[:notice] = "Lesson was already marked as completed."
    end
    
    redirect_to course_chapter_lesson_path(@course, @chapter, @lesson)
  end

  private

  def set_course_and_chapter
    @course = Course.find(params[:course_id])
    @chapter = @course.chapters.find(params[:chapter_id])
  end

  def set_lesson
    @lesson = @chapter.lessons.find(params[:id])
  end

  def lesson_params
    params.require(:lesson).permit(:title, :description, :content, :markdown_content, :position, :duration, :video_url)
  end

  def authorize_instructor!
    unless current_user.id == @course.instructor_id
      redirect_to courses_path, alert: 'You are not authorized to manage this course.'
    end
  end

  def check_enrollment
    enrollment = current_user.enrollments.find_by(course: @course)
    
    unless enrollment&.valid_for_access? || @course.public?
      redirect_to course_path(@course), alert: 'You must be enrolled in this course to access lessons.'
    end
  end
end 