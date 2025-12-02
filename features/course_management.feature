Feature: Course management
  As an admin
  I want to create, edit, and delete courses
  So that I can manage the courses in the system

  @course_crud
  Scenario: Admin creates a new course
    Given I am signed in as a "admin"
    And I am on the dashboard page
    When I follow "New Course"
    And I fill in "Name" with "Intro to Testing"
    And I fill in "CRN" with "CSCE606"
    And I fill in "Description" with "A short course about testing practices."
    And I press "Create Course"
    Then I should see "Course was successfully created"
    And I should see "Intro to Testing" within the courses list

  Scenario: Admin edits an existing course
    Given I am signed in as a "admin"
    And a course exists with name "Intro to Testing" and CRN "CSCE606"
    And I am on the course page for "Intro to Testing"
    When I follow "Edit Course"
    And I fill in "Name" with "Advanced Testing"
    And I press "Update Course"
    Then I should see "Course was successfully updated"
    And I should see "Advanced Testing"

  Scenario: Admin deletes a course
    Given I am signed in as a "admin"
    And a course exists with name "Intro to Testing" and CRN "CSCE606"
    And I am on the course page for "Intro to Testing"
    When I press "Delete Course"
    Then I should see "Course was successfully deleted"
    And I should not see "Intro to Testing"

  Scenario: Student cannot access course creation or editing
    Given I am signed in as a "student"
    And a course exists with name "Intro to Testing" and CRN "CSCE606"
    When I visit the course creation page
    Then I should see "Access Denied"
    And I should be on the dashboard page
    When I visit the edit page for the course "Intro to Testing"
    Then I should see "Access Denied"

  Scenario: Student can view course details but not see management options
    Given I am signed in as a "student"
    And a course exists with name "Intro to Testing" and CRN "CSCE606"
    When I am on the course page for "Intro to Testing"
    Then I should see "Intro to Testing"
    And I should see "CSCE606"
    And I should not see "Edit Course"
    And I should not see "Delete Course"
    When I am on the dashboard page
    Then I should not see "New Course"

  Scenario: Course Moderator can view course details but not see management options
    Given I am signed in as a "course_moderator"
    And a course exists with name "Intro to Testing" and CRN "CSCE606"
    When I am on the course page for "Intro to Testing"
    Then I should see "Intro to Testing"
    And I should see "CSCE606"
    And I should not see "Edit Course"
    And I should not see "Delete Course"
    When I am on the dashboard page
    Then I should not see "New Course"

  Scenario: All users can access courses list via My Courses button
    Given I am signed in as a "student"
    And a course exists with name "Intro to Testing" and CRN "CSCE606"
    When I am on the dashboard page
    And I follow "View Courses"
    Then I should see "My Courses"
    And I should see "Intro to Testing"
    And I should not see "New Course"

  Scenario: Admin can see course management options on courses index
    Given I am signed in as a "admin"
    And a course exists with name "Intro to Testing" and CRN "CSCE606"
    When I am on the dashboard page
    And I follow "View Courses"
    Then I should see "My Courses"
    And I should see "Intro to Testing"
    And I should see "New Course"
