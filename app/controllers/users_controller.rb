class UsersController < ApplicationController
  before_action :authenticate_user!
  
  def dashboard
    @user = current_user
    @enrollments = @user.enrollments.includes(:course).order(created_at: :desc)
    @completed_chapters_count = @user.completed_chapters_count
    @completed_lessons_count = CompletedLesson.where(enrollment_id: @user.enrollments.pluck(:id)).count
    @points = @user.points
  end
  
  def profile
    @user = current_user
    @recent_activities = @user.activities.recent.limit(5)
    @user_achievements = @user.user_achievements.includes(:achievement).recent.limit(6)
    @total_achievements = @user.user_achievements.count
    @completed_courses = @user.enrollments.where(status: :completed).count
  end
end 