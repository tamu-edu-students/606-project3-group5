class UsersController < ApplicationController
  before_action :require_login
  before_action :require_role_selection, except: [ :select_role, :update_role ]

  def select_role
    @user = current_user
    
    # If user is already an admin, redirect to dashboard
    if @user.role == 'admin'
      redirect_to dashboard_path, notice: 'You already have admin access.'
      return
    end
    
    # If user is authorized for admin but doesn't have role yet, assign it
    if @user.authorized_admin? && @user.role.blank?
      @user.update!(role: 'admin')
      redirect_to dashboard_path, notice: 'Admin access granted automatically.'
      return
    end
  end

  def update_role
    @user = current_user

    if valid_role?(params[:role])
      was_role_change = @user.role.present?
      @user.update!(role: params[:role])
      message = was_role_change ? "Role updated successfully!" : "Role selected successfully!"
      redirect_to dashboard_path, notice: message
    else
      flash.now[:alert] = "Please select a valid role."
      render :select_role
    end
  end

  private

  def valid_role?(role)
    return false unless %w[admin course_moderator student].include?(role)
    
    # Only allow admin role for authorized users
    if role == 'admin'
      return current_user.authorized_admin?
    end
    
    true
  end

  def require_role_selection
    return unless current_user&.role.blank?
    
    # If user is authorized admin, assign role automatically
    if current_user.authorized_admin?
      current_user.update!(role: 'admin')
      return
    end
    
    redirect_to select_role_path
  end
end
