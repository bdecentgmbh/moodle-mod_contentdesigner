@mod @mod_contentdesigner @javascript
Feature: Hide and show elements in the editor
  In order to prepare content without showing it yet
  As a teacher
  I need to hide and show elements in the editor as often as I like

  Background:
    Given the following "users" exist:
      | username | firstname | lastname | email                |
      | teacher1 | Teacher   | 1        | teacher1@example.com |
      | student1 | Student   | 1        | student1@example.com |
    And the following "courses" exist:
      | fullname | shortname | category |
      | Course 1 | C1        | 0        |
    And the following "course enrolments" exist:
      | user     | course | role           |
      | teacher1 | C1     | editingteacher |
      | student1 | C1     | student        |
    And the following "activity" exists:
      | activity | contentdesigner |
      | name     | Demo content    |
      | course   | C1              |

  Scenario: The eye icon hides an element again after showing it
    Given I am on the "Demo content" "contentdesigner activity" page logged in as teacher1
    And I create "heading" cdelement with the following fields to these values:
      | Heading text | Hidden heading |
      | Title        | Hidden heading |
    And I click on "Editor" "link" in the ".secondary-navigation" "css_element"
    # Hide, show and hide again, without reloading the editor.
    When I click on "li.element-heading[data-title='Hidden heading'] [data-action='status']" "css_element"
    And I wait until the page is ready
    Then "li.element-heading[data-title='Hidden heading'] .element-item.not-visible" "css_element" should exist
    And I click on "li.element-heading[data-title='Hidden heading'] [data-action='status']" "css_element"
    And I wait until the page is ready
    And "li.element-heading[data-title='Hidden heading'] .element-item.not-visible" "css_element" should not exist
    And I click on "li.element-heading[data-title='Hidden heading'] [data-action='status']" "css_element"
    And I wait until the page is ready
    And "li.element-heading[data-title='Hidden heading'] .element-item.not-visible" "css_element" should exist
    # The last state is saved.
    And I reload the page
    And "li.element-heading[data-title='Hidden heading'] .element-item.not-visible" "css_element" should exist
    And "li.element-heading[data-title='Hidden heading'] [data-action='status'] .fa-eye-slash" "css_element" should exist
    And I am on the "Demo content" "contentdesigner activity" page logged in as student1
    And I should not see "Hidden heading"
