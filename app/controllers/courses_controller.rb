class CoursesController < ApplicationController
  before_action :require_login
  before_action :require_admin, only: [ :new, :create, :edit, :update, :destroy ]
  before_action :set_course, only: [ :show, :edit, :update, :destroy ]

  def index
    @courses = Course.all
  end

  def show
    @channels = @course.channels.page(params[:page]).per(10)
  end

  def new
    @course = Course.new
  end

  def create
    @course = Course.new(course_params)
    @course.creator = current_user

    if @course.save
      flash[:notice] = "Course was successfully created."
      redirect_to courses_path
    else
      render :new
    end
  end

  def edit
  end

  def update
    if @course.update(course_params)
      flash[:notice] = "Course was successfully updated."
      redirect_to @course
    else
      render :edit
    end
  end

  def destroy
    @course.destroy
    flash[:notice] = "Course was successfully deleted."
    redirect_to courses_path
  end

  private

  def set_course
    @course = Course.find(params[:id])
  end

  def course_params
    params.require(:course).permit(:name, :crn, :description)
  end

  def require_admin
    unless current_user&.role == "admin"
      flash[:alert] = "Access Denied"
      redirect_to dashboard_path
    end
  end
end
