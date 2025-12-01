class QuizAttemptsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_quiz
  before_action :set_enrollment
  before_action :set_attempt, only: [:show, :submit]
  before_action :ensure_enrolled!
  before_action :ensure_lessons_completed!, only: [:new, :create]
  before_action :ensure_not_completed!, only: [:submit]

  def index
    @attempts = @quiz.quiz_attempts.where(enrollment: @enrollment).order(created_at: :desc)
  end

  def show
    redirect_to new_course_chapter_quiz_attempt_path(@course, @chapter, @quiz) unless @attempt.completed_at
  end

  def new
    if @quiz.passed_by?(@enrollment)
      redirect_to course_chapter_quiz_attempts_path(@course, @chapter, @quiz),
                  notice: 'You have already passed this quiz!'
      return
    end

    @attempt = @quiz.quiz_attempts.build(enrollment: @enrollment)
    @questions = @quiz.quiz_questions
  end

  def create
    @attempt = @quiz.quiz_attempts.build(enrollment: @enrollment)
    
    if @attempt.save
      redirect_to course_chapter_quiz_attempt_path(@course, @chapter, @quiz, @attempt),
                  notice: 'Quiz attempt started. Good luck!'
    else
      @questions = @quiz.quiz_questions
      render :new, status: :unprocessable_entity
    end
  end

  def submit
    @attempt.answers = params[:answers]
    @attempt.complete!

    if @attempt.passed?
      redirect_to course_chapter_quiz_attempts_path(@course, @chapter, @quiz),
                  notice: "Congratulations! You passed the quiz with a score of #{@attempt.score}!"
    else
      redirect_to course_chapter_quiz_attempts_path(@course, @chapter, @quiz),
                  alert: "You did not pass the quiz. Your score was #{@attempt.score}. Try again!"
    end
  end

  private

  def set_quiz
    @chapter = Chapter.find(params[:chapter_id])
    @course = @chapter.course
    @quiz = @chapter.quiz
  end

  def set_enrollment
    @enrollment = current_user.enrollments.find_by(course: @course)
  end

  def set_attempt
    @attempt = @quiz.quiz_attempts.find(params[:id])
  end

  def ensure_enrolled!
    unless @enrollment
      redirect_to course_path(@course),
                  alert: 'You must be enrolled in this course to take the quiz.'
    end
  end

  def ensure_lessons_completed!
    unless @chapter.lessons.all? { |lesson| lesson.completed_by?(@enrollment) }
      redirect_to course_chapter_path(@course, @chapter),
                  alert: 'You must complete all lessons before taking the quiz.'
    end
  end

  def ensure_not_completed!
    if @attempt.completed_at?
      redirect_to course_chapter_quiz_attempt_path(@course, @chapter, @quiz, @attempt),
                  alert: 'This attempt has already been completed.'
    end
  end
end 