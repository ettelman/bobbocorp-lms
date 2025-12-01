class CoursesController < ApplicationController
  before_action :authenticate_user!, except: [:index, :show]
  before_action :set_course, only: [:show, :edit, :update, :destroy, :enroll, :unenroll]
  before_action :authorize_instructor!, only: [:edit, :update, :destroy]

  def index
    if params[:filter] == 'public'
      @courses = Course.public_courses.includes(:instructor)
    else
      @courses = Course.all.includes(:instructor)
    end
  end

  def show
    @chapters = @course.chapters.includes(:lessons)
    
    if user_signed_in?
      @enrollment = current_user.enrollments.find_by(course: @course)
      @enrolled = @enrollment&.valid_for_access? || @course.public?
      @completed = @enrollment&.completed?
    else
      @enrolled = false
      @completed = false
    end
  end

  def new
    @course = Course.new(instructor: current_user)
  end

  def create
    @course = Course.new(course_params)
    @course.instructor = current_user

    if @course.save
      redirect_to @course, notice: 'Course was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @course.update(course_params)
      redirect_to @course, notice: 'Course was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @course.destroy
    redirect_to courses_url, notice: 'Course was successfully destroyed.'
  end

  def enroll
    if current_user.enrollments.where(course: @course).exists?
      redirect_to @course, alert: 'You are already enrolled in this course.'
      return
    end
    
    @enrollment = current_user.enrollments.new(course: @course)
    
    if @enrollment.save
      redirect_to @course, notice: 'Successfully enrolled in the course!'
    else
      redirect_to @course, alert: "Enrollment failed: #{@enrollment.errors.full_messages.join(', ')}"
    end
  end

  def unenroll
    enrollment = current_user.enrollments.find_by(course: @course)
    
    if enrollment
      if Enrollment.unenroll(enrollment)
        redirect_to @course, notice: 'Successfully dropped from the course.'
      else
        redirect_to @course, alert: "Could not drop the course: #{enrollment.errors.full_messages.join(', ')}"
      end
    else
      redirect_to @course, alert: 'You are not enrolled in this course.'
    end
  end

  private

  def set_course
    @course = Course.find(params[:id])
  end

  def course_params
    params.require(:course).permit(:title, :description, :status, :thumbnail, :public, :completion_bonus)
  end

  def authorize_instructor!
    unless current_user == @course.instructor
      redirect_to @course, alert: 'You are not authorized to edit this course.'
    end
  end
end
