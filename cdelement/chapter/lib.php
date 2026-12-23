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

/**
 * Chapter element libarary methods defined.
 *
 * @package   cdelement_chapter
 * @copyright  2022 bdecent gmbh <https://bdecent.de>
 * @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later
 */

defined('MOODLE_INTERNAL') || die();

require_once($CFG->dirroot . '/mod/contentdesigner/classes/editor.php');
 /**
  * Update the completion of chapter and generate the progress bar for the current module contents.
  *
  * @param array $args list of parameters such as context and chapter details.
  * @return string Html of progress bar.
  */
function cdelement_chapter_output_fragment_update_progressbar($args) {
    [, $cm] = \mod_contentdesigner\local\access::from_context($args['context'], \mod_contentdesigner\local\access::VIEW);
    return mod_contentdesigner\editor::get_element('chapter', $cm->id)->build_progress();
}

/**
 * Whether a tool of Learning Tools (local_learningtools) is installed in a version that keeps items of chapters
 * (itemtype and itemid, since version 2025041701 of the bookmarks and the notes).
 *
 * @param string $tool The tool: bookmarks or note.
 * @return bool
 */
function cdelement_chapter_learningtool_supports_chapters(string $tool): bool {
    $info = \core_plugin_manager::instance()->get_plugin_info('ltool_' . $tool);
    return $info && !empty($info->versiondb) && $info->versiondb >= 2025041701;
}

/**
 * Whether Learning Tools is installed with bookmarks of chapters.
 *
 * @return bool
 */
function cdelement_chapter_has_learningtools() {
    return cdelement_chapter_learningtool_supports_chapters('bookmarks');
}

/**
 * Whether a Learning Tools tool can be used in a chapter: the tool is installed with chapter items, enabled in
 * Learning Tools, Learning Tools is shown on this page (its visibility settings), and the user has the tool's
 * capability. Otherwise the chapter's button would show but do nothing, because Learning Tools loads the tool's
 * script only where it is available.
 *
 * Older Learning Tools versions without these functions are only checked for the capability.
 *
 * @param string $tool Tool short name: bookmarks or note
 * @param \context $context Module context
 * @return bool
 */
function cdelement_chapter_learningtool_available(string $tool, \context $context): bool {
    global $CFG;
    if (!cdelement_chapter_learningtool_supports_chapters($tool)) {
        return false;
    }
    require_once($CFG->dirroot . '/local/learningtools/lib.php');
    if (
        function_exists('local_learningtools_get_subplugins')
            && !array_key_exists($tool, local_learningtools_get_subplugins())
    ) {
        return false;
    }
    if (function_exists('local_learningtools_tools_visible_on_page') && !local_learningtools_tools_visible_on_page()) {
        return false;
    }
    $capability = ['bookmarks' => 'ltool/bookmarks:createbookmarks', 'note' => 'ltool/note:createnote'][$tool];
    return get_capability_info($capability) && has_capability($capability, $context);
}
