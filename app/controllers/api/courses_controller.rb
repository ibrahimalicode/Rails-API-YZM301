class Api::CoursesController < ApplicationController
  def index
    render json: Course.all
  end

  def show
    render json: Course.find(params[:id])
  end

  def create
    course = Course.create(course_params)
    render json: course
  end

  def destroy
    course = Course.find(params[:id])
    begin
      Course.transaction { course.destroy! }
      head :no_content
    rescue ActiveRecord::InvalidForeignKey => e
      render json: { error: 'Cannot delete course because dependent records exist' }, status: :conflict
    rescue ActiveRecord::RecordNotDestroyed => e
      render json: { error: course.errors.full_messages.join(', ') }, status: :unprocessable_entity
    end
  end

  private
  def course_params
    params.require(:course).permit(:title, :description)
  end
end
