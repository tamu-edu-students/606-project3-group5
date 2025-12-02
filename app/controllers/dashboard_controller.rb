class DashboardController < ApplicationController
  include ApplicationHelper

  before_action :require_login
  before_action :require_role_selection

  def index
    @user = current_user
    @courses = @user.courses
    @recent_posts = []  # TODO: Implement recent posts functionality
  end

  private

  def require_role_selection
    if current_user&.role.blank?
      redirect_to select_role_path, notice: "Please select your role first."
    end
  end
end
