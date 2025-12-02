# Role selection step definitions

Given(/^I am a new user who just signed in via Google OAuth$/) do
  @user = FactoryBot.create(:user,
    role: nil,
    email: "newuser#{rand(1000..9999)}@tamu.edu",
    netid: "newuser#{rand(1000..9999)}"
  )

  # Mock OAuth session
  OmniAuth.config.test_mode = true
  OmniAuth.config.mock_auth[:google_oauth2] = OmniAuth::AuthHash.new({
    provider: 'google_oauth2',
    uid: @user.google_uid,
    info: {
      email: @user.email,
      name: @user.full_name
    }
  })

  # Simulate OAuth callback to create session
  visit '/auth/google_oauth2/callback'
end

Given(/^I am on the role selection page$/) do
  visit select_role_path
end

Given(/^I am signed in as a "([^"]*)"$/) do |role|
  @user = FactoryBot.create(:user,
    role: role,
    email: "#{role}user#{rand(1000..9999)}@tamu.edu",
    netid: "#{role}user#{rand(1000..9999)}"
  )

  # Mock OAuth session
  OmniAuth.config.test_mode = true
  OmniAuth.config.mock_auth[:google_oauth2] = OmniAuth::AuthHash.new({
    provider: 'google_oauth2',
    uid: @user.google_uid,
    info: {
      email: @user.email,
      name: @user.full_name
    }
  })

  # Simulate OAuth callback and session creation
  visit '/auth/google_oauth2/callback'
end

When(/^I select "([^"]*)" as my role$/) do |role_name|
  role_value = case role_name
  when "Course Moderator"
    "course_moderator"
  when "Student"
    "student"
  else
    raise "Unsupported role option: #{role_name}"
  end

  choose("role_#{role_value}")

  # Track target role for post-submission assertions
  @pending_role_selection = role_value
end

When(/^I press "([^"]*)"$/) do |button_text|
  click_button(button_text)
end

When(/^I press "([^"]*)" without selecting a role$/) do |button_text|
  click_button(button_text)
end

When(/^I visit the role selection page$/) do
  visit select_role_path
end

When(/^I submit "([^"]*)" as my role directly$/) do |role_name|
  role_value = case role_name
  when "Administrator"
    "admin"
  when "Course Moderator"
    "course_moderator"
  when "Student"
    "student"
  else
    role_name.downcase
  end

  page.driver.submit :patch, update_role_path, { role: role_value }
end

When(/^I try to visit the dashboard page directly$/) do
  visit dashboard_path
end

Then(/^I should see "([^"]*)"$/) do |text|
  expect(page).to have_content(text)
end

Then(/^I should be on the dashboard page$/) do
  expect(current_path).to eq(dashboard_path)
end

Then(/^I should be on the role selection page$/) do
  # When rendering after a failed form submission, we stay on the update_role URL
  # but the content should show the role selection page
  expect(page).to have_content("Course Moderator")
  expect(page).to have_content("Student")
  expect(page).to have_button("Continue")
end

Then(/^I should be redirected to the dashboard page$/) do
  expect(current_path).to eq(dashboard_path)
end

Then(/^I should be redirected to the role selection page$/) do
  expect(current_path).to eq(select_role_path)
end

When(/^I visit the change role page$/) do
  visit select_role_path
end

Then(/^my role should be "([^"]*)"$/) do |expected_role|
  expect(@user.reload.role).to eq(expected_role)
end
