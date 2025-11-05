Feature: LMS API endpoints
  As a frontend client
  I want to exercise the API endpoints
  So that I can be confident they return expected data

  Background:
    Given the API base is "http://localhost:3000"

  Scenario: Get courses returns a list
    Given the following courses exist:
      | title             | description               |
      | Ruby on Rails     | Learn Rails from scratch |
      | JavaScript Basics | Intro to JS              |
    When I request GET "/api/courses"
    Then the response status should be 200
    And the response should contain "Ruby on Rails"
    And the JSON response should contain at least 2 items

  Scenario: Get lessons returns a list
    Given the following lessons exist:
      | title               | content                    | course_id |
      | Rails Models        | Understanding models       | 1 |
      | Rails Controllers   | Understanding controllers  | 1 |
      | JS Variables        | Learn JS variables         | 2 |
    When I request GET "/api/lessons"
    Then the response status should be 200
    And the JSON response should contain at least 2 items

  Scenario: Get assignments returns a list
    Given the following assignments exist:
      | title        | due_date   | course_id |
      | Build a Blog App | 2025-10-29 | 1 |
      | JS Quiz       | 2025-10-25 | 2 |
    When I request GET "/api/assignments"
    Then the response status should be 200
    And the JSON response should contain at least 2 items

  Scenario: Get enrollments returns a list
    Given the following enrollments exist:
      | user_id | course_id |
      | 1       | 1         |
    When I request GET "/api/enrollments"
    Then the response status should be 200

  Scenario: Get users returns a list
    Given the following users exist:
      | name | email             |
      | alice    | alice@example.com |
      | bob      | bob@example.com   |
    When I request GET "/api/users"
    Then the response status should be 200
    And the JSON response should contain at least 2 items

  # example CRUD for courses
  Scenario: Create / update / delete a course
    When I send POST "/api/courses" with body:
      """
      { "title": "New Course", "description": "created via cucumber" }
      """
    Then the response status should be 200
    And the response should contain "New Course"
    