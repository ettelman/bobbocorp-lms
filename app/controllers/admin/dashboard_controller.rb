module Admin
  class DashboardController < ApplicationController
    before_action :authenticate_user!
    before_action :require_admin
    
    def index
      @users = User.order(created_at: :desc)
      @courses = Course.order(created_at: :desc)
      @chapters = Chapter.order(created_at: :desc)
      @enrollments = Enrollment.order(created_at: :desc)
    end
    
    private
    
    def require_admin
      unless current_user.admin?
        redirect_to root_path, alert: "You don't have permission to access this page."
      end
    end
  end
end 