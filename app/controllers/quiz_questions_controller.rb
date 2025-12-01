class QuizQuestionsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_quiz
  before_action :set_question, only: [:edit, :update, :destroy]
  before_action :ensure_instructor!

  def new
    @question = @quiz.quiz_questions.build
  end

  def create
    @question = @quiz.quiz_questions.build(question_params)
    
    if @question.save
      redirect_to course_chapter_quiz_path(@quiz.chapter.course, @quiz.chapter, @quiz),
                  notice: 'Question was successfully added.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @question.update(question_params)
      redirect_to course_chapter_quiz_path(@quiz.chapter.course, @quiz.chapter, @quiz),
                  notice: 'Question was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @question.destroy
    redirect_to course_chapter_quiz_path(@quiz.chapter.course, @quiz.chapter, @quiz),
                notice: 'Question was successfully deleted.'
  end

  private

  def set_quiz
    @quiz = Quiz.find(params[:quiz_id])
  end

  def set_question
    @question = @quiz.quiz_questions.find(params[:id])
  end

  def ensure_instructor!
    unless current_user == @quiz.chapter.course.instructor
      redirect_to course_chapter_quiz_path(@quiz.chapter.course, @quiz.chapter, @quiz),
                  alert: 'You are not authorized to manage quiz questions.'
    end
  end

  def question_params
    params.require(:quiz_question).permit(
      :question,
      :question_type,
      :correct_answer,
      :explanation,
      :points,
      options: []
    )
  end
end 