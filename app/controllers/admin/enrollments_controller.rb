module Admin
  class EnrollmentsController < ApplicationController
    before_action :authenticate_user!
    before_action :require_admin
    before_action :set_enrollment, only: [:show, :edit, :update, :destroy]
    
    def index
      @enrollments = Enrollment.includes(:user, :course).order(created_at: :desc)
    end
    
    def show
    end
    
    def new
      @enrollment = Enrollment.new
      @users = User.where(admin: false).order(:email)
      @courses = Course.order(:title)
    end
    
    def create
      @enrollment = Enrollment.new(enrollment_params)
      
      if @enrollment.save
        redirect_to admin_enrollments_path, notice: 'Enrollment was successfully created.'
      else
        @users = User.where(admin: false).order(:email)
        @courses = Course.order(:title)
        render :new, status: :unprocessable_entity
      end
    end
    
    def edit
      @users = User.where(admin: false).order(:email)
      @courses = Course.order(:title)
    end
    
    def update
      if @enrollment.update(enrollment_params)
        redirect_to admin_enrollments_path, notice: 'Enrollment was successfully updated.'
      else
        @users = User.where(admin: false).order(:email)
        @courses = Course.order(:title)
        render :edit, status: :unprocessable_entity
      end
    end
    
    def destroy
      @enrollment.destroy
      redirect_to admin_enrollments_path, notice: 'Enrollment was successfully deleted.'
    end
    
    private
    
    def set_enrollment
      @enrollment = Enrollment.find(params[:id])
    end
    
    def enrollment_params
      params.require(:enrollment).permit(:user_id, :course_id, :status)
    end
    
    def require_admin
      unless current_user.admin?
        redirect_to root_path, alert: "You don't have permission to access this page."
      end
    end
  end
end 