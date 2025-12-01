class ChaptersController < ApplicationController
  before_action :authenticate_user!
  before_action :set_course
  before_action :authorize_instructor!, except: [ :show, :index ]
  before_action :check_enrollment_or_instructor, only: [ :show, :index ]
  before_action :set_chapter, only: [ :show, :edit, :update, :destroy, :move ]

  def index
    @chapters = @course.chapters.includes(:lessons)
  end

  def show
    @lessons = @chapter.lessons
    
    # If user is signed in and not the instructor, get their enrollment info
    if user_signed_in? && current_user != @course.instructor
      @enrollment = current_user.enrollments.find_by(course: @course)
      @completed_count = 0
      
      if @enrollment
        # Count completed lessons in this chapter for this enrollment
        @completed_count = @chapter.lessons
          .joins(:completed_lessons)
          .where(completed_lessons: { enrollment: @enrollment })
          .count
          
        # Calculate completion percentage
        @percent_complete = @lessons.any? ? ((@completed_count.to_f / @lessons.count) * 100).round : 0
      end
    end
  end

  def new
    @chapter = @course.chapters.new
  end

  def create
    @chapter = @course.chapters.new(chapter_params)

    if @chapter.save
      redirect_to course_chapter_path(@course, @chapter), notice: "Chapter was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @chapter.update(chapter_params)
      redirect_to course_chapter_path(@course, @chapter), notice: "Chapter was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @chapter.destroy
    redirect_to course_path(@course), notice: "Chapter was successfully deleted."
  end

  def move
    direction = params[:direction]

    if direction == "up" && @chapter.position > 1
      previous_chapter = @course.chapters.find_by(position: @chapter.position - 1)
      previous_chapter.update(position: @chapter.position)
      @chapter.update(position: @chapter.position - 1)
    elsif direction == "down"
      next_chapter = @course.chapters.find_by(position: @chapter.position + 1)
      if next_chapter
        next_chapter.update(position: @chapter.position)
        @chapter.update(position: @chapter.position + 1)
      end
    end

    redirect_to course_path(@course)
  end

  private

  def set_course
    @course = Course.find(params[:course_id])
  end

  def set_chapter
    @chapter = @course.chapters.find(params[:id])
  end

  def chapter_params
    params.require(:chapter).permit(:title, :description, :position, :video_url, :points)
  end

  def authorize_instructor!
    unless current_user.id == @course.instructor_id
      redirect_to courses_path, alert: "You are not authorized to manage this course."
    end
  end

  def check_enrollment_or_instructor
    return if current_user.id == @course.instructor_id

    @enrollment = current_user.enrollments.find_by(course: @course)
    unless @enrollment&.valid_for_access? || @course.public?
      redirect_to course_path(@course), alert: "You must be enrolled in this course to view its chapters."
    end
  end
end

