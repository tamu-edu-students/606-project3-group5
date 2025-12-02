class UsersController < ApplicationController
  before_action :require_login
  before_action :require_role_selection, except: [ :select_role, :update_role ]

  def select_role
    @user = current_user
    
    # If user is authorized for admin but doesn't have role yet, assign it automatically
    if User.auto_assign_admin? && @user.authorized_admin? && @user.role.blank?
      @user.update!(role: 'admin')
      redirect_to dashboard_path, notice: 'Admin access granted automatically.'
      return
    end

    # Prevent role changes after the first selection
    if @user.role.present?
      redirect_to dashboard_path, alert: 'You have already selected a role.'
      return
    end

    render 'profiles/select_role'
  end

  def update_role
    @user = current_user
    role_param = params[:role] || params.dig(:user, :role)

    # Disallow updates once a role is set
    if @user.role.present?
      redirect_to dashboard_path, alert: 'You have already selected a role.'
      return
    end

    unless valid_role?(role_param)
      flash.now[:alert] = "Please select a valid role."
      @user.assign_attributes(role: role_param)
      render 'profiles/select_role', status: :unprocessable_entity
      return
    end

    @user.update!(role: role_param)
    redirect_to dashboard_path, notice: "Role selected successfully!"
  end

  private

  def valid_role?(role)
    # Admin role cannot be manually selected - it's auto-assigned based on email
    %w[course_moderator student].include?(role)
  end

  def require_role_selection
    return unless current_user&.role.blank?
    
    # If user is authorized admin, assign role automatically
    if User.auto_assign_admin? && current_user.authorized_admin?
      current_user.update!(role: 'admin')
      return
    end
    
    redirect_to select_role_path
  end
end
