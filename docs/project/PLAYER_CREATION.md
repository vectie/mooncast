# From watching to a reusable cut

The [product review](MOONCAST_PRODUCT_REVIEW_2026-12-13.md) describes five outcomes.
These are the eight implementation slices, not eight new screens. Keep watching
independent of a commercial project; require an explicit action to process media.
Keep a source immutable and derive outputs from occurrences in a cut.

| Slice | User action | Acceptance probe |
| --- | --- | --- |
| 1 · Source | Open a specific result or local file; mark while watching | Return to the same content and position without binding by filename |
| 2 · Transcript | Import, search, correct and select timed speech | An existing subtitle file works without a model; edits survive reopening |
| 3 · Rough cut | Audition, reorder, repeat, undo and export selections | B–A–B has three occurrences; the last B has picture, sound and the right subtitle |
| 4 · Long media | Process speech in resumable windows | Interrupt, resume and select beyond two hours without replaying the whole film |
| 5 · Storyboard | Turn a local article into timed scenes | Change narration, image or duration without rewriting the source |
| 6 · Alternatives | Compare two assemblies and keep useful parts | Hear the difference, inspect context, protect accepted selections |
| 7 · Versions | Render different formats and review a specific result | Follow a timecoded note back to its occurrence; preserve the old result |
| 8 · Series | Apply a saved method to new material | Preview the change without inheriting private sources or approvals |

All times in the creation path are integer milliseconds. The single-track
contract is normal speed with hard cuts; monitoring speed is not edit speed.
Existing commercial release, rights, cost and approval decisions remain separate.
A local render is not publication, and a preset is not evidence of adoption.

## How to use the desktop build

Open **Player** after Review, or go to `/apps/mooncast/editor/player`. Run the
matching UI and service from the same checkout. These changes do not update
an already installed Mac app.

1. **Watch.** Use **Open video or audio** or **Open in Player** on a combined
   video, video/audio asset preview or export. A local File plays via a blob URL.
   The previous source can be reopened in the same session. The player also
   records position locally. **Back to editing** leaves the project untouched.
2. **Work from text.** Open **Transcript & rough cut**. Import SRT, WebVTT,
   Whisper JSON/TSV or tab-separated Audacity regions. Search checks both
   languages. Click a timestamp for context, **At playhead** for its page,
   **Timing** to loop, adjust by 100 ms or take a range including pauses.
   Source corrections clear the affected translations. Exact replacement
   shows the count before applying. **Edit this use** overrides one occurrence.
3. **Assemble.** Use **Mark in**, seek, then **Add from…**; alternatively use
   the full source or add individual lines. Drag numbered rows or use Earlier
   and Later. Repeat, lock and remove are in Options. Listen to the rough cut,
   then export MP4. Download source or cut SRT/VTT from **Download subtitles**.
   If there are matching lines the MP4 includes a selectable text stream.
4. **Transcribe.** **Generate transcript** is separate from Live captions.
   Choose Whisper or local Qwen ASR. The Player language selects optional
   translation via local Index. Windows are up to eight seconds, with one
   approximate interval per result, not word alignment. Pause stops subsequent
   requests; resume starts at the last saved boundary. Empty windows remain
   available for listening. Overlaps become suggestions, never silent rewrites.
5. **Make an explainer.** Under **Create from an article**, import paragraphs
   separated by blank lines, a JSON article with sections (heading and array
   of paragraphs), or a saved board. Original text and the article's source list
   remain separate from narration. Set a minimum duration, use an image or title
   and a recording, installed macOS voice or silent timing. Recording takes
   precedence. **Save storyboard** includes the working text and attachments.
   Render locally and open the video to seed editable cuts and narration cues.
   Identical scenes reuse their media; the final movie is assembled separately.
6. **Compare.** **Compare local cuts** uses the first three search hits and
   merges nearby context, or suggests a different order for distinct hits.
   Listen to each option, append it, add a single excerpt, or replace unlocked
   material while keeping locked shots first. This is deterministic matching,
   not semantic verification. Check that conditions and caveats survive.
7. **Review.** Render at source size, 1280×720, 720×1280 or 1080×1080. Fit
   preserves the full frame with padding. Open **Review exports**, select a
   version and add a note at the paused frame. The note maps back to an exact
   occurrence and source time. Resolve or reopen feedback, save review JSON
   or restore a prior edit. Local acceptance requires no unresolved notes.
8. **Reuse.** On a locally accepted version, name a timing preset. In another
   source use **Use a series preset**, preview from a mark or the beginning,
   and append. Only the chosen name, durations and frame setting cross over.
   Undo restores the previous assembly and frame. No media or decision transfers.

## Data and limits

- The [Player update](../../ui/rabbita-mooncast/editor/player_update.mbt)
  owns source and speech events independently of project generations.
  [Assembly](../../ui/rabbita-mooncast/editor/cut_room.mbt) separates immutable
  source time from ordered occurrences. [Transcript projection](../../ui/rabbita-mooncast/editor/cut_transcript.mbt)
  intersects half-open ranges and advances the output clock once per occurrence.
  Local file identity is SHA-256 of concatenated hex SHA-256s of 4 MiB blocks.
  It is not the canonical whole-file digest of a governed asset.
- Reopen the original file in the same browser profile and origin. Drafts,
  review snapshots and presets use local storage, subject to browser quota.
  The last 40 undo steps are in memory only. Storyboards need explicit saving.
  Clearing browser data loses these references; it does not remove service files.
- Watching a local file does not upload media. Export and transcription send
  it to the **serving Mooncast instance**. Use loopback for local processing.
  Staged media, partial uploads, generated scenes and exports persist in the
  service's editor render storage. A stop does not kill an already running
  encoder. The [source handler](../../studio_service/player_source.mbt)
  validates completed blocks and reuses known service-owned paths. Unsupported
  asset URLs require downloading the file and reopening it locally.
- Current desktop limits: local files up to 2,000,000,000 bytes, transcript
  imports up to 8 MiB, story/render requests up to 16 MiB, 1–64 scenes or
  selections. Cut rendering expects one H.264/HEVC video and at most one audio
  stream. It produces H.264 at 30 fps and AAC if audio exists. Audio-only
  files are for listening and transcription. This is a single-source rough
  cut, not an import into the commercial multitrack editor.
- The local engines use the existing Whisper binary/model settings and
  loopback ports 18731/18732 for Qwen/Index. There is no cloud fallback.
  Mac narration uses installed voices via `say`. The code does not infer
  rights or create an external provider order.

## Verification · 2026-12-13

Isolated native host and production Rabbita bundle, synthetic inputs only:

| Probe | Observed |
| --- | --- |
| Browser reopen and upload | 5.8 MiB local MP4, TSV import, B–A–B draft recovered after reload, two-block upload and export |
| Timing | The initial export gained 60 ms. Cumulative frame rounding and independent audio concatenation brought video, AAC and subtitles to **6.500 s each**. Streamed GET matched the stored MP4 SHA-256 |
| Long clock | Browser played and exported 02:00:05–02:00:08 from a 02:00:12 synthetic video. The reviewed result lasted 3.000 s. Separate tests round-tripped 5,100 bilingual cues and resumed across two hours |
| Local speech | Real Whisper recognized the expected word in generated English speech. The 16 s browser pass retained overlapping imported cues and flagged one window without text |
| Story | Edited text survived voice selection and rendering. Two 5 s scenes reopened as a 1280×720 editable assembly. A native test checked a voice longer than the minimum |
| Feedback and reuse | A note blocked acceptance until resolved. Saved timing previewed, appended and undid. Drag/undo and distinct first/last B subtitles verified in the browser |
| Layout and build | 1280 px desktop and 375 px narrow window. No document overflow at 375 px. Editor JS 1,802.06 kB (248.80 kB gzip); the existing Vite large-chunk warning remains |

The full native suite passed 361 tests using the bundled FFmpeg pair. The JS
suite passed 175 tests. The real-Whisper opt-in test ran separately with
`MOONCAST_LOCAL_CAPTION_TEST_AUDIO` and `MOONCAST_LOCAL_CAPTION_TEST_EXPECT_SOURCE`.
For native tests set `MOONCAST_FFMPEG_BIN` and `MOONCAST_FFPROBE_BIN` to absolute
paths under `.tools/ffmpeg/darwin_arm64`; the tested Homebrew build lacks
`drawtext`. Use `moon test --target native --strip -j 3` at the root and
`moon test --target js --strip -j 2`, then `npm run build`, in the UI module.

**Not qualified here:** the full private 44-clip movie, long-form translation
quality, cluster model availability, packaged WKWebView/fullscreen or mobile.
The larger [review](MOONCAST_PRODUCT_REVIEW_2026-12-13.md) also proposes
MoonBook revision sync, factual dependency tracking, semantic agent editing,
multi-source project insertion, independent offline reviewer exchange and
series rules beyond timing. Those are not provided by these eight local slices.
