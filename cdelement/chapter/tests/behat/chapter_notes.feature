@mod @mod_contentdesigner @cdelement_chapter @chapter_notes  @javascript
Feature: Check content designer chapter element notes tool support
  Background:
    Given the following "users" exist:
      | username | firstname | lastname | email |
      | teacher1 | Teacher | 1 | teacher1@example.com |
      | student1 | Student | 1 | student1@example.com |
    And the following "courses" exist:
      | fullname | shortname | category |
      | Course 1 | C1        | 0        |
    And the following "course enrolments" exist:
      | user | course | role |
      | teacher1 | C1 | editingteacher |
      | student1 | C1 | student |
    And the following "activity" exists:
      | activity    | contentdesigner              |
      | name        | Demo content                 |
      | intro       | Contentdesigner Description  |
      | course      | C1                           |
    And I log out
    And I am on the "Demo content" "contentdesigner activity" page logged in as teacher1
    And I click on "Editor" "link" in the ".secondary-navigation" "css_element"
    And I click on ".contentdesigner-addelement .fa-plus" "css_element"
    And I click on ".elements-list li[data-element=chapter]" "css_element" in the ".modal-body" "css_element"
    And I set the following fields to these values:
      | Title          | First chapter |
      | Display title  | 1             |
      | Visibility     | Visible       |
      | Learning Tools | Enabled       |
    And I press "Create element"
    And I click on "Editor" "link" in the ".secondary-navigation" "css_element"
    And I click on ".contentdesigner-addelement .fa-plus" "css_element"
    And I click on ".elements-list li[data-element=paragraph]" "css_element" in the ".modal-body" "css_element"
    And I set the following fields to these values:
      | Content  | Lorem Ipsum is simply dummy text of the printing and typesetting industry.|
      | Title    | Paragraph 01 |
    And I press "Create element"
    And I log out

  @javascript
  Scenario: Use notes tool for chapter element content.
    Given I am on the "Demo content" "contentdesigner activity" page logged in as student1
    Then I should see "Notes" in the ".toolbar-block" "css_element"
    # Take a note.
    And I click on "Notes" "button" in the ".toolbar-block" "css_element"
    And I should see "Take notes" in the ".modal-title" "css_element"
    And I set the field "ltnoteeditor" to "Test note 1"
    And I press "Save changes"
    Then I should see "Note added. You can view your notes under Profile > Learning Tools > Notes."
    And I should see "(1)" in the ".toolbar-block .content-designer-learningtool-note .badge" "css_element"
    # Add a second note.
    And I click on "Notes" "button" in the ".toolbar-block" "css_element"
    And I should see "Take notes" in the ".modal-title" "css_element"
    And I set the field "ltnoteeditor" to "Test note 2"
    And I press "Save changes"
    Then I should see "(2)" in the ".toolbar-block .content-designer-learningtool-note .badge" "css_element"
    # Notes page of Learning Tools.
    And I visit "/local/learningtools/ltool/note/list.php"
    Then I should see "Test note 1"
    And I should see "Test note 2"
    # Delete a note there: the chapter counts one note again.
    When I open the action menu in ".ltool-overview-item:nth-child(1)" "css_element"
    And I choose "Delete" in the open action menu
    And I should see "Are you sure you want to permanently delete this note?"
    And I press "Delete"
    Then I should see "Note deleted"
    And I am on the "Demo content" "contentdesigner activity" page
    Then I should see "(1)" in the ".toolbar-block .content-designer-learningtool-note .badge" "css_element"

  @javascript
  Scenario: Notes are counted for each chapter.
    Given I am on the "Demo content" "contentdesigner activity" page logged in as teacher1
    And I click on "Editor" "link" in the ".secondary-navigation" "css_element"
    And I click on ".contentdesigner-addelement .fa-plus" "css_element"
    And I click on ".elements-list li[data-element=chapter]" "css_element" in the ".modal-body" "css_element"
    And I set the following fields to these values:
      | Title          | Second chapter |
      | Display title  | 1              |
      | Visibility     | Visible        |
      | Learning Tools | Enabled        |
    And I press "Create element"
    And I log out
    And I am on the "Demo content" "contentdesigner activity" page logged in as student1
    And I click on "Notes" "button" in the "//li[contains(concat(' ', normalize-space(@class), ' '), ' chapters-list ')][contains(., 'First chapter')]" "xpath_element"
    And I should see "Take notes" in the ".modal-title" "css_element"
    And I set the field "ltnoteeditor" to "Note on the first chapter"
    And I press "Save changes"
    Then I should see "(1)" in the "//li[contains(concat(' ', normalize-space(@class), ' '), ' chapters-list ')][contains(., 'First chapter')]//button[contains(@class, 'content-designer-learningtool-note')]//span[contains(@class, 'badge')]" "xpath_element"
    And "//li[contains(concat(' ', normalize-space(@class), ' '), ' chapters-list ')][contains(., 'Second chapter')]//button[contains(@class, 'content-designer-learningtool-note')]//span[contains(@class, 'badge')]" "xpath_element" should not exist
    And I reload the page
    Then I should see "(1)" in the "//li[contains(concat(' ', normalize-space(@class), ' '), ' chapters-list ')][contains(., 'First chapter')]//button[contains(@class, 'content-designer-learningtool-note')]//span[contains(@class, 'badge')]" "xpath_element"
    And "//li[contains(concat(' ', normalize-space(@class), ' '), ' chapters-list ')][contains(., 'Second chapter')]//button[contains(@class, 'content-designer-learningtool-note')]//span[contains(@class, 'badge')]" "xpath_element" should not exist
