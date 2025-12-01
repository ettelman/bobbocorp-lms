module Admin
  class UsersController < ApplicationController
    before_action :authenticate_user!
    before_action :require_admin
    before_action :set_user, only: [:show, :edit, :update, :destroy, :courses]
    
    def index
      @users = User.order(:email)
      @users = @users.where("email LIKE ?", "%#{params[:query]}%") if params[:query].present?
      
      # Add pagination if available
      @users = @users.page(params[:page]).per(10) if @users.respond_to?(:page)
    end
    
    def show
    end
    
    def new
      @user = User.new
    end
    
    def create
      @user = User.new(user_params)
      
      if @user.save
        redirect_to admin_users_path, notice: 'User was successfully created.'
      else
        render :new, status: :unprocessable_entity
      end
    end
    
    def edit
    end
    
    def update
      if params[:user][:password].blank?
        params[:user].delete(:password)
        params[:user].delete(:password_confirmation)
      end
      
      if @user.update(user_params)
        redirect_to admin_users_path, notice: 'User was successfully updated.'
      else
        render :edit, status: :unprocessable_entity
      end
    end
    
    def destroy
      if @user == current_user
        redirect_to admin_users_path, alert: 'You cannot delete yourself.'
      else
        @user.destroy
        redirect_to admin_users_path, notice: 'User was successfully deleted.'
      end
    end
    
    def courses
      @enrollments = @user.enrollments.includes(:course)
      @available_courses = Course.where.not(id: @user.enrolled_courses.pluck(:id))
    end
    
    def enroll_user
      @user = User.find(params[:user_id])
      @course = Course.find(params[:course_id])
      
      # Check if user is already enrolled
      if @user.enrollments.exists?(course: @course)
        redirect_to courses_admin_user_path(@user), alert: 'User is already enrolled in this course'
        return
      end
      
      @enrollment = @user.enrollments.new(course: @course)
      
      if @enrollment.save
        redirect_to courses_admin_user_path(@user), notice: 'User was successfully enrolled in the course'
      else
        redirect_to courses_admin_user_path(@user), alert: "Enrollment failed: #{@enrollment.errors.full_messages.join(', ')}"
      end
    end
    
    def unenroll_user
      @user = User.find(params[:user_id])
      @course = Course.find(params[:course_id])
      
      enrollment = @user.enrollments.find_by(course: @course)
      
      if enrollment
        enrollment.update(status: :dropped)
        redirect_to courses_admin_user_path(@user), notice: 'User was successfully unenrolled from the course'
      else
        redirect_to courses_admin_user_path(@user), alert: 'User is not enrolled in this course'
      end
    end
    
    private
    
    def set_user
      @user = User.find(params[:id])
    end
    
    def user_params
      params.require(:user).permit(:email, :password, :password_confirmation, :admin, :name)
    end
    
    def require_admin
      unless current_user&.admin?
        flash[:alert] = "You don't have permission to access this page"
        redirect_to root_path
      end
    end
  end
end 