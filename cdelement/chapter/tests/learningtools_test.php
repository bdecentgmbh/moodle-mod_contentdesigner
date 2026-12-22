<?php
// This file is part of Moodle - http://moodle.org/
//
// Moodle is free software: you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published by
// the Free Software Foundation, either version 3 of the License, or
// (at your option) any later version.
//
// Moodle is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
// GNU General Public License for more details.
//
// You should have received a copy of the GNU General Public License
// along with Moodle.  If not, see <http://www.gnu.org/licenses/>.

namespace cdelement_chapter;

/**
 * Tests of the Learning Tools buttons on chapters.
 *
 * @package    cdelement_chapter
 * @copyright  2026 bdecent gmbh <https://bdecent.de>
 * @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later
 */
#[\PHPUnit\Framework\Attributes\CoversFunction('cdelement_chapter_learningtool_available')]
final class learningtools_test extends \advanced_testcase {
    /**
     * A chapter only offers the tools that are enabled in Learning Tools and shown on the page.
     */
    public function test_learningtool_available(): void {
        global $CFG, $DB, $PAGE;
        require_once($CFG->dirroot . '/mod/contentdesigner/cdelement/chapter/lib.php');
        $this->resetAfterTest();
        if (!cdelement_chapter_has_learningtools()) {
            $this->markTestSkipped('Learning Tools is not installed.');
        }
        $course = $this->getDataGenerator()->create_course();
        $student = $this->getDataGenerator()->create_and_enrol($course, 'student');
        $module = $this->getDataGenerator()->create_module('contentdesigner', ['course' => $course->id]);
        [$course, $cm] = get_course_and_cm_from_cmid($module->cmid, 'contentdesigner');
        $context = \context_module::instance($cm->id);
        $this->setUser($student);
        $PAGE->set_cm($cm, $course);
        $PAGE->set_url('/mod/contentdesigner/view.php', ['id' => $cm->id]);

        $this->assertTrue(cdelement_chapter_learningtool_available('bookmarks', $context));
        $this->assertTrue(cdelement_chapter_learningtool_available('note', $context));

        // Bookmarks disabled in Learning Tools: no bookmark button, the note button stays.
        $DB->set_field('local_learningtools_products', 'status', 0, ['shortname' => 'bookmarks']);
        if (function_exists('local_learningtools_reset_enabled_tools_cache')) {
            local_learningtools_reset_enabled_tools_cache();
        }
        $this->assertFalse(cdelement_chapter_learningtool_available('bookmarks', $context));
        $this->assertTrue(cdelement_chapter_learningtool_available('note', $context));

        // Learning Tools hidden in this course by its visibility setting (Learning Tools 1.4 and later).
        if (function_exists('local_learningtools_tools_visible_on_page')) {
            set_config('fabbuttonvisible', 'specificcate', 'local_learningtools');
            set_config('visiblecategories', '', 'local_learningtools');
            $this->assertFalse(cdelement_chapter_learningtool_available('note', $context));
        }
    }
}
