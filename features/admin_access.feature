Feature: Admin access
  As an authorized administrator
  I want my access to be provisioned automatically
  So that I can manage the platform without extra steps

  Background:
    Given the admin configuration allows "test_admin@tamu.edu"

  Scenario: Authorized admin skips role selection on sign in
    When I sign in with Google as "test_admin@tamu.edu"
    Then I should be on the dashboard page
    And I should see "Successfully signed in!"
    And the current user role should be "admin"

  Scenario: Existing user with admin email is promoted to admin
    Given an existing user "test_admin@tamu.edu" with role "student"
    When I sign in with Google as "test_admin@tamu.edu"
    Then I should be on the dashboard page
    And the current user role should be "admin"

  Scenario: Development admin helper grants access
    Given the application environment is "development"
    When I visit the dev admin login page
    And I fill in "Email" with "dev_admin@tamu.edu"
    And I press "Grant Admin Access"
    Then I should be on the dashboard page
    And the current user role should be "admin"

  Scenario: Unauthorized user cannot gain admin privileges
    When I sign in with Google as "random_user@tamu.edu"
    Then I should be on the role selection page
    And I should not see "Successfully signed in!"
    And the current user role should not be "admin"

  Scenario: Admin auto-assignment disabled in production
    Given the application environment is "production"
    When I sign in with Google as "test_admin@tamu.edu"
    Then I should be on the role selection page
    And the current user role should not be "admin"
