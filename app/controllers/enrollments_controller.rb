class EnrollmentsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_enrollment, only: [:show, :destroy]
  before_action :set_course, only: [:create, :destroy]

  def index
    @enrollments = current_user.enrollments.includes(:course)
  end

  def show
  end

  def create
    @enrollment = current_user.enrollments.new(course: @course, status: :active)

    if @enrollment.save
      redirect_to course_path(@course), notice: 'Successfully enrolled in the course!'
    else
      redirect_to course_path(@course), alert: 'Could not enroll in the course.'
    end
  end

  def destroy
    @enrollment.update(status: :dropped)
    redirect_to course_path(@course), notice: 'Successfully unenrolled from the course.'
  end

  private

  def set_enrollment
    @enrollment = current_user.enrollments.find(params[:id])
  end

  def set_course
    @course = Course.find(params[:course_id])
  end
end 