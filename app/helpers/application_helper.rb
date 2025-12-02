module ApplicationHelper
  def can_manage_courses?(user = current_user)
    user&.role == "admin"
  end

  def can_manage_channels?(user = current_user)
    user&.role == "admin"
  end
end
