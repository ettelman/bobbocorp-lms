class QuizzesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_chapter
  before_action :set_quiz, only: [:show, :edit, :update, :destroy]
  before_action :ensure_instructor!

  def new
    @quiz = @chapter.build_quiz
  end

  def create
    @quiz = @chapter.build_quiz(quiz_params)
    
    if @quiz.save
      redirect_to course_chapter_quiz_path(@chapter.course, @chapter, @quiz),
                  notice: 'Quiz was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @questions = @quiz.quiz_questions.includes(:quiz)
  end

  def edit
  end

  def update
    if @quiz.update(quiz_params)
      redirect_to course_chapter_quiz_path(@chapter.course, @chapter, @quiz),
                  notice: 'Quiz was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @quiz.destroy
    redirect_to course_chapter_path(@chapter.course, @chapter),
                notice: 'Quiz was successfully deleted.'
  end

  private

  def set_chapter
    @chapter = Chapter.find(params[:chapter_id])
  end

  def set_quiz
    @quiz = @chapter.quiz
  end

  def ensure_instructor!
    unless current_user == @chapter.course.instructor
      redirect_to course_chapter_path(@chapter.course, @chapter),
                  alert: 'You are not authorized to manage this quiz.'
    end
  end

  def quiz_params
    params.require(:quiz).permit(:title, :description, :passing_score, :required_for_completion)
  end
end 