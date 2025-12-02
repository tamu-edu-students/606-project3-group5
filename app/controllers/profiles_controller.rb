class ProfilesController < ApplicationController
  before_action :require_login
  before_action :redirect_if_role_present, only: :select_role

  def edit
    @user = current_user
  end

  # first-time role selection only
  def select_role
    @user = current_user
  end

  def update
    @user = current_user
    # Only allow updating role during first-time selection via select_role path
    base_params = params.require(:user).permit(:first_name, :last_name)
    allow_role = @user.role.blank? && request.path == role_path
    
    if allow_role && params[:user][:role].present?

      
      # Validate role selection
      unless valid_role?(params[:user][:role])
        flash.now[:alert] = "Please select a valid role."
        render :select_role, status: :unprocessable_entity
        return
      end
      
      base_params[:role] = params[:user][:role]
    end

    if @user.update(base_params)
      notice = allow_role ? "Role selected successfully!" : "Profile updated successfully."
      redirect_to dashboard_path, notice: notice
    else
      target_view = allow_role ? :select_role : :edit
      render target_view, status: :unprocessable_entity
    end
  end

  private

  def redirect_if_role_present
    if current_user.role.present?
      redirect_to dashboard_path
    end
  end

  def valid_role?(role)
    # Admin role can only be selected by authorized users
    if role == 'admin'
      return current_user.authorized_admin?
    end
    %w[course_moderator student].include?(role)
  end
end
