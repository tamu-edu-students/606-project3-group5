require 'securerandom'

Given(/^the admin configuration allows "([^"]*)"$/) do |email|
  config_path = Rails.root.join('config', 'admin_emails.yml')

  allow(File).to receive(:exist?).and_wrap_original do |method, *args|
    args.first == config_path ? true : method.call(*args)
  end

  allow(YAML).to receive(:load_file).and_wrap_original do |method, path|
    if path == config_path
      { Rails.env => [email] }
    else
      method.call(path)
    end
  end

  User.instance_variable_set(:@admin_emails, nil)
end

Given(/^the application environment is "([^"]*)"$/) do |environment|
  allow(Rails).to receive(:env).and_return(ActiveSupport::StringInquirer.new(environment))
  User.instance_variable_set(:@admin_emails, nil)
end

Given(/^an existing user "([^"]*)" with role "([^"]*)"$/) do |email, role|
  @user = FactoryBot.create(:user,
    email: email,
    role: role,
    netid: email.split('@').first,
    provider: 'google_oauth2',
    google_uid: SecureRandom.uuid
  )
end

When(/^I sign in with Google as "([^"]*)"$/) do |email|
  name = email.split('@').first

  OmniAuth.config.test_mode = true
  OmniAuth.config.mock_auth[:google_oauth2] = OmniAuth::AuthHash.new(
    provider: 'google_oauth2',
    uid: SecureRandom.uuid,
    info: {
      name: name.titleize,
      email: email
    }
  )

  visit '/auth/google_oauth2/callback'

  @user = User.find_by(email: email)
end

When(/^I visit the dev admin login page$/) do
  visit '/dev/admin_login'
end

Then(/^the current user role should be "([^"]*)"$/) do |expected_role|
  expect(@user).to be_present
  expect(@user.reload.role).to eq(expected_role)
end

Then(/^the current user role should not be "([^"]*)"$/) do |unexpected_role|
  expect(@user).to be_present
  expect(@user.reload.role).not_to eq(unexpected_role)
end
