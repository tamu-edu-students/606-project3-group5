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

  Scenario: New user selects course moderator role
    Given I am on the role selection page
    When I select "Course Moderator" as my role
    And I press "Continue"
    Then I should see "Role selected successfully"
    And I should be on the dashboard page
    And my role should be "course_moderator"

  Scenario: New user selects student role
    Given I am on the role selection page
    When I select "Student" as my role
    And I press "Continue"
    Then I should see "Role selected successfully"
    And I should be on the dashboard page
    And my role should be "student"

  Scenario: User with existing role can access role selection to change it
    Given I am signed in as a "course_moderator"
    When I visit the role selection page
    Then I should be on the role selection page
    And I should see "Change Your Role"

  Scenario: User tries to continue without selecting role
    Given I am on the role selection page
    When I press "Continue" without selecting a role
    Then I should see "Please select a valid role"
    And I should be on the role selection page

  Scenario: User without role cannot access other pages
    Given I am a new user who just signed in via Google OAuth
    When I try to visit the dashboard page directly
    Then I should be redirected to the role selection page

  Scenario: User can change their role from dashboard
    Given I am signed in as a "student"
    When I am on the dashboard page
    And I follow "Change Role"
    Then I should be on the role selection page
    When I select "Course Moderator" as my role
    And I press "Continue"
    Then I should see "Role updated successfully"
    And I should be on the dashboard page
    And my role should be "course_moderator"

  Scenario: User can change their role directly
    Given I am signed in as a "course_moderator"
    When I visit the change role page
    Then I should be on the role selection page
    And I should see "Change Your Role"
    When I select "Student" as my role
    And I press "Continue"
    Then I should see "Role updated successfully"
    And my role should be "student"

  Scenario: Course Moderator changing to student loses elevated access
    Given I am signed in as a "course_moderator"
    When I am on the dashboard page
    And I follow "Change Role"
    Then I should be on the role selection page
    When I select "Student" as my role
    And I press "Continue"
    Then I should see "Role updated successfully"
    And my role should be "student"

  Scenario: Student changing to course moderator gains elevated access
    Given I am signed in as a "student"
    When I am on the dashboard page
    And I follow "Change Role"
    Then I should be on the role selection page
    When I select "Course Moderator" as my role
    And I press "Continue"
    Then I should see "Role updated successfully"
    And my role should be "course_moderator"

  Scenario: Authorized admin user gets admin role automatically
    Given I am an authorized admin user "mihirsanjay@tamu.edu"
    When I log in via Google OAuth
    Then I should be redirected to the dashboard
    And my role should be set to "admin"
    And I should not have accessed the role selection page