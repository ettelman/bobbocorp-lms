class HomeController < ApplicationController
  def index
    # Get featured courses for the carousel
    @featured_courses = Course.published.includes(:instructor, :chapters).order("RANDOM()").limit(3)
    
    # Get a hero course (different from featured courses)
    @hero_course = Course.published.where.not(id: @featured_courses.pluck(:id)).order("RANDOM()").first
    
    # Get random lessons for the lesson snippets
    @featured_lessons = Lesson.joins(:course)
                             .where(courses: { status: :published })
                             .includes(course: :instructor, chapter: {})
                             .order("RANDOM()")
                             .limit(2)
    
    # Get public courses
    @public_courses = Course.public_courses.includes(:instructor).limit(3)
    
    # Stats for the hero section
    @course_count = Course.published.count
    @student_count = User.where(admin: false).count
    @lesson_count = Lesson.joins(:course).where(courses: { status: :published }).count
  end
end
