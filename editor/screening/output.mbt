///|
fn escape_html(text : String) -> String {
  text
  .replace_all(old="&", new="&amp;")
  .replace_all(old="<", new="&lt;")
  .replace_all(old=">", new="&gt;")
  .replace_all(old="\"", new="&quot;")
  .replace_all(old="'", new="&#39;")
}

///|
/// Embedded data avoids local-file fetch/CORS requirements. Never insert raw HTML.
fn script_data(plan : Plan) -> String {
  Json(plan)
  .stringify()
  .replace_all(old="<", new="\\u003c")
  .replace_all(old=">", new="\\u003e")
  .replace_all(old="&", new="\\u0026")
}

///|
fn player_script() -> String {
  compiled_player
}

///|
/// A standalone player: no fetch, external scripts, analytics or server required.
pub fn Plan::html(
  self : Plan,
  source_name : String,
  source_sha256 : String,
) -> String {
  let out = StringBuilder()
  out.write_string(
    "<!doctype html>\n<html lang=\"en\"><head><meta charset=\"utf-8\"><meta name=\"viewport\" content=\"width=device-width, initial-scale=1\"><title>" +
    escape_html(self.title) +
    "</title><style>",
  )
  out.write_string(
    "body{margin:0;background:#f3f4f1;color:#172326;font:16px/1.5 system-ui,sans-serif}header,main,footer{max-width:1180px;margin:auto;padding:1.2rem}h1{margin:.2rem 0}a{color:#005c77}button,input,select,textarea{font:inherit}textarea{width:95%;max-width:50rem;padding:.5rem}#review-notes>li{padding:.8rem;border-bottom:1px solid #98a7ab}#review-notes .controls button{width:auto}button{cursor:pointer;padding:.5rem .7rem;border:1px solid #98a7ab;border-radius:5px;background:white;color:inherit}button:hover{background:#e9f2f3}:focus-visible{outline:3px solid #b75200;outline-offset:3px}.layout{display:grid;grid-template-columns:minmax(0,2fr) minmax(260px,1fr);gap:1.5rem}video{display:block;width:100%;max-height:65vh;background:#101a20}.controls{display:flex;flex-wrap:wrap;gap:.6rem;align-items:center;margin:.8rem 0}ol{padding-left:1.5rem}li{margin:.4rem 0}li button{text-align:left;width:100%}.current{background:#d8efec;border-left:4px solid #006957}.words{white-space:pre-wrap}.transcript{max-height:60vh;overflow:auto}.time{font-variant-numeric:tabular-nums;color:#40525a}.muted{color:#45575e}#caption-fallback{white-space:pre-wrap;background:#102026;color:white;padding:1rem}input{max-width:95%;padding:.5rem}footer{overflow-wrap:anywhere}noscript{display:block;border:2px solid #9a6400;padding:1rem}@media(max-width:800px){.layout{display:block}.transcript{max-height:none}}@media print{video,.controls,.search,.skip{display:none}.layout{display:block}.transcript{max-height:none;overflow:visible}button{border:0}.current{background:transparent}}",
  )
  out.write_string(
    "</style></head><body><a class=\"skip\" href=\"#screening\">Skip to screening</a><header><h1>" +
    escape_html(self.title) +
    "</h1><p>" +
    escape_html(source_name) +
    " · " +
    @clock.time(self.duration_ms) +
    "</p><p class=\"muted\">Offline editorial screening. This folder contains an exact media copy and operator-selected sidecars. It records no client acceptance, publication permission or delivery.</p></header><main id=\"screening\"><noscript>JavaScript is off. Play the video with its native controls and read the transcript below. Search, caption overlay and click-to-seek need JavaScript. Caption and chapter sidecars can be downloaded below.</noscript><div class=\"layout\"><section aria-label=\"Video screening\"><video id=\"player\" controls preload=\"metadata\" playsinline src=\"media.mp4\" aria-label=\"Screening video\">Your browser needs a local H.264/AAC video player.</video><p id=\"caption-fallback\" hidden></p><div class=\"controls\"><button type=\"button\" data-nudge-ms=\"-5000\">Back 5 seconds</button><button type=\"button\" data-nudge-ms=\"5000\">Forward 5 seconds</button><label>Speed <select id=\"speed\"><option value=\"0.75\">0.75×</option><option value=\"1\" selected>1×</option><option value=\"1.25\">1.25×</option><option value=\"1.5\">1.5×</option><option value=\"2\">2×</option></select></label><button id=\"captions-toggle\" type=\"button\" aria-pressed=\"true\"" +
    (if self.cues.is_empty() { " hidden" } else { "" }) +
    ">Captions on</button></div><p id=\"playback-status\" role=\"status\">Use Play, or choose a chapter or transcript cue to seek. Seeking never starts playback.</p><div class=\"controls\" role=\"group\" aria-label=\"Repeat a review range\"><button id=\"range-start\" type=\"button\">Mark A here</button><button id=\"range-end\" type=\"button\">Mark B here</button><button id=\"range-repeat\" type=\"button\" aria-pressed=\"false\" disabled>Repeat off</button><button id=\"range-clear\" type=\"button\">Clear range</button></div><p id=\"range-status\" role=\"status\">Mark A then B to repeat a review range.</p><h2>Chapters</h2>",
  )
  if self.chapters.is_empty() {
    out.write_string("<p>No chapter draft supplied.</p>")
  } else {
    out.write_string("<ol>")
    for i, chapter in self.chapters {
      out.write_string(
        "<li><button type=\"button\" data-chapter-index=\"" +
        i.to_string() +
        "\" data-seek-ms=\"" +
        chapter.start_ms.to_string() +
        "\"><span class=\"time\">" +
        @clock.time(chapter.start_ms) +
        "</span> " +
        escape_html(chapter.title) +
        "</button></li>",
      )
    }
    out.write_string("</ol>")
  }
  out.write_string(
    "<section aria-labelledby=\"chapter-author-title\"><h3 id=\"chapter-author-title\">Author chapters while watching</h3><p>Start a new set of chapter markers from playback. Session markers use whole milliseconds; supplied native chapters keep their original clock and are unchanged. Capture, label, preview and apply each marker. Download FFmetadata before closing this page.</p><button id=\"chapter-author-capture\" type=\"button\" disabled>Capture chapter start here</button><div id=\"chapter-author-editor\" hidden><label for=\"chapter-author-label\">Chapter label</label><input id=\"chapter-author-label\" type=\"text\" maxlength=\"200\" disabled><label for=\"chapter-author-start\">Start (ms)</label><input id=\"chapter-author-start\" type=\"text\" inputmode=\"numeric\" maxlength=\"16\" disabled><div class=\"controls\"><button id=\"chapter-author-recapture\" type=\"button\" disabled>Use current position</button><button id=\"chapter-author-preview\" type=\"button\" disabled>Preview marker intervals</button><button id=\"chapter-author-apply\" type=\"button\" disabled>Apply marker</button><button id=\"chapter-author-cancel\" type=\"button\" disabled>Cancel edit</button></div></div><p id=\"chapter-author-preview-status\" role=\"status\" hidden></p><p id=\"chapter-author-status\" role=\"status\"></p><ol id=\"chapter-author-list\"></ol><button id=\"chapter-author-download\" type=\"button\" disabled>Download authored chapters (FFmetadata)</button><p class=\"muted\">The final chapter ends at the screening duration. Leading time before the first marker has no chapter. Downloads contain no native project identity and do not change the video, supplied chapter draft, captions or feedback notebook.</p></section></section><section aria-labelledby=\"transcript-title\"><h2 id=\"transcript-title\">Transcript</h2><div class=\"search\"><label for=\"search\">Find spoken text</label><br><input id=\"search\" type=\"search\" placeholder=\"Search supplied captions\"><p id=\"search-count\" role=\"status\">" +
    self.cues.length().to_string() +
    " of " +
    self.cues.length().to_string() +
    " cues</p></div>",
  )
  if self.cues.is_empty() {
    out.write_string(
      "<p>No caption draft supplied. This screening has no supplied caption overlay or transcript.</p>",
    )
  }
  out.write_string("<ol class=\"transcript\">")
  for i, cue in self.cues {
    out.write_string(
      "<li data-cue-index=\"" +
      i.to_string() +
      "\"><button type=\"button\" data-seek-ms=\"" +
      cue.start_ms.to_string() +
      "\"><span class=\"time\">" +
      @clock.time(cue.start_ms) +
      "–" +
      @clock.time(cue.end_ms) +
      "</span><br><span class=\"words\">" +
      escape_html(cue.text) +
      "</span></button><button type=\"button\" data-caption-edit-index=\"" +
      i.to_string() +
      "\">Edit caption " +
      (i + 1).to_string() +
      "</button></li>",
    )
  }
  out.write_string(
    (
      #|<li style="list-style:none"><section aria-labelledby="caption-clock-title"><h3 id="caption-clock-title">Synchronize the caption track</h3><p>Delay or advance all current captions, or fit two caption times to two observed speech positions. Use milliseconds. Positive offset delays captions. Source times refer to the currently applied caption clock. Preview lists changes without altering playback captions; apply to audition, then download to keep them.</p><label for="caption-clock-mode">Timing method</label><select id="caption-clock-mode"><option value="offset">Constant offset</option><option value="anchors">Two speech anchors</option></select><label for="caption-clock-offset">Offset (ms)</label><input id="caption-clock-offset" value="0" inputmode="numeric"><label for="caption-clock-source-first">First source caption time (ms)</label><input id="caption-clock-source-first" inputmode="numeric"><label for="caption-clock-target-first">First target speech time (ms)</label><input id="caption-clock-target-first" inputmode="numeric"><button id="caption-clock-capture-first" type="button">Capture first target from player</button><label for="caption-clock-source-last">Last source caption time (ms)</label><input id="caption-clock-source-last" inputmode="numeric"><label for="caption-clock-target-last">Last target speech time (ms)</label><input id="caption-clock-target-last" inputmode="numeric"><button id="caption-clock-capture-last" type="button">Capture last target from player</button><button id="caption-clock-preview" type="button">Preview track timing</button><button id="caption-clock-apply" type="button" disabled>Apply track timing</button><button id="caption-clock-cancel" type="button">Cancel clock preview</button><p id="caption-clock-status" role="status">All cues use the same mapping. No speech detection or automatic approval.</p><ol id="caption-clock-list"></ol></section></li>
    ),
  )
  out.write_string(
    "<li style=\"list-style:none\"><section aria-labelledby=\"caption-resume-title\"><h3 id=\"caption-resume-title\">Resume saved caption corrections</h3><p>Reopen corrected JSON downloaded from this screening. The recorded media SHA-256, duration and cue count must match. Review wording and timing changes before replacing the applied session draft. Download current corrections first to keep a recovery copy. This does not verify the media file or approve captions.</p><label for=\"caption-resume-file\">Saved corrected-caption JSON (up to 16 MiB)</label><input id=\"caption-resume-file\" type=\"file\" accept=\".json,application/json\"><button id=\"caption-resume-apply\" type=\"button\" disabled>Apply previewed saved captions</button><button id=\"caption-resume-cancel\" type=\"button\">Cancel saved draft preview</button><p id=\"caption-resume-status\" role=\"status\" aria-live=\"polite\">Choose a saved draft to preview. Nothing is uploaded.</p><ol id=\"caption-resume-list\"></ol></section></li>",
  )
  out.write_string(
    "</ol></section></div><section aria-labelledby=\"caption-edit-title\"><h2 id=\"caption-edit-title\">Correct caption wording and timing</h2><p>Edit a supplied cue while screening. Enter whole milliseconds or capture the current playback position. Preview timing corrections, then apply or cancel. Wording-only corrections can be applied directly. Download an ordinary caption draft for the existing caption editor or a WebVTT sidecar. Original files and the supplied context in feedback briefs remain unchanged.</p><p id=\"caption-edit-anchor\" role=\"status\"></p><label for=\"caption-edit-text\">Caption wording</label><br><textarea id=\"caption-edit-text\" rows=\"3\" maxlength=\"2000\" disabled></textarea><div class=\"controls\"><label for=\"caption-edit-start\">Start (ms)</label><input id=\"caption-edit-start\" type=\"text\" inputmode=\"numeric\" maxlength=\"16\" disabled><button id=\"caption-capture-start\" type=\"button\" disabled>Use current position as start</button><label for=\"caption-edit-end\">End (ms)</label><input id=\"caption-edit-end\" type=\"text\" inputmode=\"numeric\" maxlength=\"16\" disabled><button id=\"caption-capture-end\" type=\"button\" disabled>Use current position as end</button></div><div class=\"controls\"><button id=\"caption-preview\" type=\"button\" disabled>Preview correction</button><button id=\"caption-edit-save\" type=\"button\" disabled>Apply correction</button><button id=\"caption-edit-cancel\" type=\"button\" disabled>Cancel edit</button><button id=\"caption-edit-restore\" type=\"button\" disabled>Use supplied wording</button><button id=\"caption-restore-timing\" type=\"button\" disabled>Use supplied timing</button></div><p id=\"caption-preview-status\" role=\"status\" hidden></p><p id=\"caption-edit-status\" role=\"status\"></p><div class=\"controls\"><button id=\"caption-download-json\" type=\"button\" disabled>Download corrected caption draft (JSON)</button><button id=\"caption-download-vtt\" type=\"button\" disabled>Download corrected captions (WebVTT)</button></div><h3>Replace caption wording</h3><p>Case-sensitive literal text, across all captions. Preview before applying; original files remain unchanged.</p><label for=\"caption-replace-find\">Find text</label><input id=\"caption-replace-find\" maxlength=\"2000\"><label for=\"caption-replace-with\">Replace with</label><input id=\"caption-replace-with\" maxlength=\"2000\"><button id=\"caption-replace-preview\" type=\"button\">Preview replacements</button><button id=\"caption-replace-apply\" type=\"button\" disabled>Apply previewed replacements</button><p id=\"caption-replace-status\" role=\"status\"></p><ol id=\"caption-replace-list\"></ol></section><section aria-labelledby=\"review-title\"><h2 id=\"review-title\">Editorial review notes</h2><p>Capture the moment before writing. Notes are local issues, never client acceptance. Download to keep your work before closing this page.</p><div class=\"controls\"><button id=\"review-point\" type=\"button\">Capture current position</button><button id=\"review-range\" type=\"button\">Use marked A–B range</button></div><p id=\"review-anchor\" role=\"status\"></p><label for=\"review-text\">Note text</label><br><textarea id=\"review-text\" rows=\"4\" maxlength=\"2000\"></textarea><div class=\"controls\"><button id=\"review-save\" type=\"button\">Add note</button><button id=\"review-cancel\" type=\"button\">Cancel edit</button></div><label for=\"review-filter\">Show issues </label><select id=\"review-filter\"><option value=\"all\">All</option><option value=\"open\">Open</option><option value=\"resolved\">Resolved</option></select><div class=\"controls\"><label for=\"review-search\">Find note text</label><input id=\"review-search\" type=\"search\" maxlength=\"2000\" placeholder=\"Search saved issues\"><label for=\"review-chapter\">Chapter scope</label><select id=\"review-chapter\"></select><label for=\"review-order\">List order</label><select id=\"review-order\"><option value=\"created\">Notebook order</option><option value=\"timeline\">Timeline order</option></select></div><div class=\"controls\"><button id=\"review-previous\" type=\"button\" disabled>Previous matching issue</button><button id=\"review-next\" type=\"button\" disabled>Next matching issue</button></div><p id=\"review-navigation\" role=\"status\"></p><p id=\"review-status\" role=\"status\"></p><div class=\"controls\"><button id=\"review-undo\" type=\"button\" disabled>Undo notebook change</button><button id=\"review-redo\" type=\"button\" disabled>Redo notebook change</button></div><p id=\"review-history-status\" role=\"status\"></p><ol id=\"review-notes\"></ol><div class=\"controls\"><button id=\"review-download\" type=\"button\">Download notebook</button><label for=\"review-file\">Load notebook JSON (up to 10 files) </label><input id=\"review-file\" type=\"file\" accept=\".json,application/json\" multiple><button id=\"review-apply\" type=\"button\" disabled>Replace current notebook</button><button id=\"review-merge\" type=\"button\" disabled>Merge into current notebook</button><button id=\"review-revision-open\" type=\"button\" disabled>Review selected notebook revisions</button><button id=\"review-discard-import\" type=\"button\" disabled>Cancel loaded notebooks</button></div><section id=\"review-revision-panel\" aria-labelledby=\"review-revision-title\" hidden><h3 id=\"review-revision-title\">Choose notebook revisions</h3><p>Use this only for a deliberately revised copy of your current notebook. Matching local IDs propose a correspondence, not reviewer identity or common history. Compare every current/incoming time, wording and status before selecting a replacement. For unrelated reviewer files, use Merge instead. Download your current notebook first to keep a recovery copy.</p><p id=\"review-revision-status\" role=\"status\"></p><ol id=\"review-revision-list\"></ol><div class=\"controls\"><button id=\"review-revision-apply\" type=\"button\" disabled>Apply selected revisions</button><button id=\"review-revision-cancel\" type=\"button\">Cancel revision review</button></div></section><h3>Readable feedback brief</h3><p>Save a standalone reading and printing copy with timecodes and supplied caption/chapter context. This does not save an editable notebook or send feedback.</p><div class=\"controls\"><label for=\"review-brief-scope\">Feedback brief scope</label><select id=\"review-brief-scope\"><option value=\"matching\" selected>Current triage matches</option><option value=\"all\">All saved notes</option></select><button id=\"review-brief-download\" type=\"button\" disabled>Download feedback brief (HTML)</button></div><p id=\"review-brief-status\" role=\"status\"></p><p id=\"review-import-status\" role=\"status\"></p><details><summary>Inspect selected files and proposed additions</summary><ol id=\"review-merge-preview\"></ol></details></section></main><footer><h2>Local files</h2><p><a href=\"media.mp4\" download>Download video</a> · <a href=\"result.json\">Bundle manifest</a>",
  )
  if !self.cues.is_empty() {
    out.write_string(
      " · <a href=\"captions.vtt\" download>WebVTT captions</a> · <a href=\"captions.json\" download>Editable caption draft</a>",
    )
  }
  if !self.chapters.is_empty() {
    out.write_string(
      " · <a href=\"chapters.vtt\" download>Chapter WebVTT</a> · <a href=\"chapters.json\" download>Editable chapters</a>",
    )
  }
  out.write_string(
    "</p><p>Source SHA-256: <span id=\"screening-source-sha256\">" +
    escape_html(source_sha256) +
    "</span></p><p>Keep the entire folder together. Browser codec support varies; the media and sidecars also work with an appropriate local player. No login or access control is provided by this folder.</p></footer><script type=\"application/json\" id=\"screening-data\">",
  )
  out.write_string(script_data(self))
  out.write_string(
    "</script><script>\n" + player_script() + "\n</script></body></html>\n",
  )
  out.to_string()
}
