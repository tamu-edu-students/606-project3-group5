Feature: Role selection
  As a new user
  I want to select my role when I first sign in with Google
  So that I can access appropriate features for my role

  Background:
    Given I am a new user who just signed in via Google OAuth

  Scenario: New user selects course moderator role
    Given I am on the role selection page
    When I select "Course Moderator" as my role
    And I press "Continue"
    Then I should see "Role selected successfully"
    And I should be on the dashboard page
    And my role should be "course_moderator"

  Scenario: New user cannot elevate to admin via forged request
    Given I am on the role selection page
    When I submit "Administrator" as my role directly
    Then I should see "Please select a valid role"
    And I should be on the role selection page

  Scenario: New user selects student role
    Given I am on the role selection page
    When I select "Student" as my role
    And I press "Continue"
    Then I should see "Role selected successfully"
    And I should be on the dashboard page
    And my role should be "student"

  Scenario: User tries to continue without selecting role
    Given I am on the role selection page
    When I press "Continue" without selecting a role
    Then I should see "Please select a valid role"
    And I should be on the role selection page

  Scenario: User without role cannot access other pages
    Given I am a new user who just signed in via Google OAuth
    When I try to visit the dashboard page directly
    Then I should be redirected to the role selection page

  Scenario: Student cannot revisit role selection after choosing
    Given I am signed in as a "student"
    When I visit the role selection page
    Then I should be redirected to the dashboard page
    And I should see "You have already selected a role"

  Scenario: Course moderator cannot revisit role selection after choosing
    Given I am signed in as a "course_moderator"
    When I visit the role selection page
    Then I should be redirected to the dashboard page
    And I should see "You have already selected a role"