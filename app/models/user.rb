class User < ApplicationRecord
  has_many :course_enrollments, dependent: :destroy
  has_many :courses, through: :course_enrollments

  # Automatically assign admin role to authorized emails
  before_validation :assign_admin_role_if_authorized, if: :email_changed?

  has_many :courses_created, class_name: "Course", foreign_key: "created_by", dependent: :nullify

  has_many :posts, dependent: :nullify
  has_many :comments, dependent: :nullify
  has_many :post_upvotes, dependent: :destroy
  has_many :comment_upvotes, dependent: :destroy

  validates :email, presence: true, uniqueness: true
  validates :first_name, presence: true
  validates :last_name, presence: true
  validates :role, inclusion: { in: %w[student course_moderator admin], allow_nil: true }

  # Create or find user from Google OAuth
  def self.from_google(auth_hash)
    # Check if email domain is allowed
    email = auth_hash.info.email
    normalized_email = email&.downcase
    unless email.end_with?("@tamu.edu")
      return nil # Return nil for unauthorized domains
    end

    # Find or create user
    user = where(email: email).first_or_create do |user|
      # Split the full name into first and last name
      name_parts = auth_hash.info.name.split(" ")
      user.first_name = name_parts.first
      user.last_name = name_parts[1..-1].join(" ") if name_parts.length > 1
      user.provider = auth_hash.provider
      user.google_uid = auth_hash.uid
      user.netid = email.split("@").first # Extract NetID from email
    end

    # Assign admin role if user is in authorized list
    if auto_assign_admin? && admin_emails.include?(normalized_email) && user.role != 'admin'
      user.update!(role: 'admin')
    end

    user
  end

  def full_name
    "#{first_name} #{last_name}".strip
  end

  # Check if user is authorized admin
  def authorized_admin?
    self.class.admin_emails.include?(email.to_s.downcase)
  end

  # Get list of admin emails from configuration file
  def self.admin_emails
    @admin_emails ||= begin
      config_path = Rails.root.join('config', 'admin_emails.yml')
      if File.exist?(config_path)
        config = YAML.load_file(config_path)
        load_environment_emails(config)
      else
        []
      end
    end
  end

  def self.auto_assign_admin?
    !Rails.env.production?
  end

private

  def self.load_environment_emails(config)
    return [] unless config

    env_key = Rails.env.to_s
    entries = config[env_key] || config[env_key&.to_sym] || []
    Array(entries).map { |entry| entry.to_s.downcase }.uniq
  end

  # Automatically assign admin role to authorized emails
  def assign_admin_role_if_authorized
    return unless self.class.auto_assign_admin?

    if self.class.admin_emails.include?(email.to_s.downcase)
      self.role = 'admin'
    end
  end
end
