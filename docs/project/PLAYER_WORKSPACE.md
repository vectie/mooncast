# MoonCast Player: watch, collect, cut

A player should be useful before there is a project. A queue answers “what
will I watch?”, a collection “what was worth keeping?”, and a cut “what
do I want to say?”. Watch locally, mark without stopping, then explicitly
choose what to make. Opening a folder should not mean rendering a film.

## Lessons and implementation order

| Phase | Reference | Goal and acceptance scenario |
|---|---|---|
| 1. Watch | [IINA](https://iina.io/blog/150-release/), [mpv](https://mpv.io/manual/stable/) | Keep the picture in view, move tools to a rail, use the keyboard, touchpad, full-screen and picture-in-picture where supported. Typing a note must not seek or edit the project. |
| 2. Play the source | [PotPlayer](https://potplayer.tv/) | Try direct playback first. Inspect streams, choose audio and timed text, make a local compatible copy for unsupported formats. |
| 3. Queue | [Resolve Source Tape](https://documents.blackmagicdesign.com/UserManuals/DaVinci-Resolve-20-Editors-Guide.pdf#page=82) | Choose several files or a folder, reorder and play continuously. Seek into another source without concatenation; find a recent file and resume. |
| 4. Find | [PotPlayer history](https://t1.kakaocdn.net/potplayer/PotPlayer/v4/Update2/UpdateEng.html) | Preview a frame without moving playback. Navigate chapters, peaks, bookmarks and cues. Step, loop a range, undo a seek and take a still. |
| 5. Read | [mpv subtitle controls](https://mpv.io/manual/stable/#keyboard-control) | Read source, translation or both; style and retime display, repeat a sentence, keep an explicitly incomplete live draft or request complete local transcription. |
| 6. Collect | [Snipd](https://www.snipd.com/all-features) | Save the last thought without pausing. Retain time, quote, translation, note and source. Search across media; take excerpts into MoonBook or MoonFind. |
| 7. Cut | [LosslessCut](https://github.com/mifi/lossless-cut), [Frame.io](https://help.frame.io/en/articles/9952618-comparison-viewer) | Arrange excerpts from multiple originals. Choose stream copy when appropriate or exact rendering. Compare specific outputs with linked playback. |
| 8. Direct | [MoonCast creation workflow](PLAYER_CREATION.md) | Give a goal and duration, inspect the agent's suggestions and evidence, refine the sequence and export an editable result. Never infer acceptance or publish. |

The motivating case is the [44-video folder](../utility-video-concat-journey.md).
The user should be able to watch it before making an export decision. A player
queue is not the editor timeline. Keep original time separate from queue and
output time, especially when the same range occurs twice.

## Boundaries

The desktop Player lives at `/apps/mooncast/editor/player`. Playback uses
the host media engine. Do not assume identical codec, native window, or
hardware support on every Mac and browser. Keep the earlier [creation
features](PLAYER_CREATION.md), [screening player](../offline-screening.md),
[caption synchronization](../screening-caption-sync.md) and
[multi-source recipes](../multi-source-transcript-reels.md) distinct from
verified Player controls. A generated draft is not a release decision.

## Using the eight phases

1. **Watch.** Go to Player. Open video or audio, open a folder, or drop
   media on the canvas. A saved draft stays closed. Use the native
   auto-hiding controls, horizontal wheel/trackpad seek, or Shortcuts.
   Space toggles, J shuttles back in steps, K pauses, L plays, Left/Right
   skip 5 s (Shift: 1 s), Shift+Backspace reverses a Player jump, and
   brackets change speed. F uses system full screen or a window-filling
   fallback. Escape returns. Picture in picture depends on the host.
   In a native PiP window HTML overlays may not appear.
2. **Tracks.** Inspect the original or make a local compatible MP4. Select a
   different audio stream for playback or import embedded text into the
   editable transcript. Importing replaces the current transcript; Undo
   restores it. The selected track follows playback, transcription, new
   moments and cut exports via a compatible MP4. Existing moments keep their
   original sources. The web engine chooses hardware decoding. There
   is no forced GPU mode, optical-disc menu support or bitmap subtitle OCR.
3. **Queue.** Files append in numeric filename order. Use Earlier, Later
   or Remove. The continuous slider traverses individual clips without
   an intermediate export. End of playback advances to the next item;
   this is not gapless decoding. Recently watched keeps up to 30 references,
   not permission to read a folder after restart. Reopen the same content
   to restore its draft and position. Matching SRT/VTT files selected
   alongside media fill an empty transcript.
4. **Navigate.** Hover the strip for an independent preview, click to
   seek. Read frame rate & chapters or generate a waveform locally. Comma
   and period step by the average frame duration (30 fps estimate before
   inspection, approximate for variable-rate video). M persists a bookmark,
   A sets start/end/stops repeat, S captures a PNG. Navigate retains the last
   capture for preview and download. I/O add a range to Transcript & cut.
5. **Captions.** Choose a live model and target, start Live captions and
   play. Qwen ASR + Index uses local ports 18731 and 18732. The alternate
   Whisper + local Qwen3 path uses Mooncast's Whisper binary and model plus
   an already installed Ollama `qwen3:4b-instruct` on loopback port 11434
   for non-Off translation. No automatic model downloads or cloud fallback.
   Choose Both, Original, Translation or Off. Appearance changes size,
   foreground, background and placement. Delay and sentence navigation
   affect timed playback, not source timestamps. Keep partial draft merges
   detected windows into uncovered intervals; existing text wins overlaps.
   For coverage use Generate transcript and review gaps. Live captions split
   at brief pauses (100 ms of quiet after at least 600 ms), or at about
   2.7 seconds of continuous audio. The original appears before translation.
   Changing the target preserves the current speech window. Long silences
   clear the overlay, not the partial draft. The two stages independently
   keep the newest waiting line; either can skip work under load.
6. **Moments.** B or Save last keeps 15, 20 or 30 s, including a small
   still, intersecting quotes and translations. Add notes and search them
   across sources. The time button returns to an available original.
   Export matching moments by source as Markdown for MoonBook or SRT for
   MoonFind (up to 512 excerpts / 32 KiB per SRT). These are interoperable
   files; no write to another product's library occurs.
7. **Reel.** Append queue to reel or Add to reel from Moments. Adjust order,
   trim boundaries in tenths of a second, remove, save sequence, or append
   previously saved JSON. Reconnect saved reel verifies a reopened queue
   without appending it. Precise MP4 normalizes to 1280×720, 30 fps, with
   silence for missing sound and conformed selectable subtitles. Fast copy
   keeps compatible complete clips at source quality; it refuses partial
   cuts instead of silently rounding to keyframes. Watch, download, restore
   or compare two outputs. A drives play/pause/seek/rate and B is muted.
   Selection and comparison do not publish or approve anything.
8. **Reel → Suggest a cut.** Set a goal, source scope and seconds. Match
   keywords ranks local text. Ask local Qwen3 sends only the goal and
   up to 60 candidate text records (including filename and times) to
   loopback Ollama. It does not inspect pixels. Only supplied excerpt IDs
   can become proposals. Duplicate quotes, overlapping source ranges and
   over-budget items are skipped. Inspect reasons and source text, exclude
   items, then explicitly append or replace. The last submitted brief and
   the sequence are reusable. Save sequence contains references, not media.

Files, streams and cached outputs stay on the machine running Studio. Use a
local Studio host for local-only processing. Local storage is origin-specific
and bounded. The existing service accepts files up to 2 GB each for editing
and up to 64 selections in one render. Switching sources while processing
abandons the current UI job. The agent and collection use the current
browser's local history, not a global index.

## Verification record

Tested the production web build against a local MoonBit Studio host with a
separate temporary data root and synthetic clips. These results describe the
browser, not a newly packaged or installed macOS application.

| Check | Observed result |
|---|---|
| Open / seek / edit / reopen | On a 25 fps MP4, moved to 5 s, changed to 1.25×, marked 5–6 s. Reopened at 6 s with rail closed and draft intact. |
| Tracks | A 640×360 MKV exposed two AAC streams and SubRip. Switching to the second stream retained 5 s; importing SubRip gave three editable lines. |
| Continuous timeline | Reordered 12 s + 7 s clips, jumped to 1.9 s and observed automatic playback of the next source. |
| Folder to film | Selected a synthetic 44-file folder, appended the queue, ran Fast copy and opened the result through Watch A. H.264, 160×90, 25 fps, 1,100 frames, 44.000 s. Reopened the folder and reconnected the same saved sequence without duplicating clips. |
| Navigation | At 2.960 s, hover decoded a separate frame at 7.514 s. Observed the audio waveform, 25 fps readout, step, bookmark and 2.960–3.960 s repeat. Captured PNG decoded at 640×360. Browser did not confirm a filesystem download. |
| Captions | Matching SRT loaded; +100 ms put the next sentence at 5.100 s. Changed color and placement. With local Whisper + Qwen3, speech and Chinese translation were visible and became editable after keeping a partial draft. First translated result was observed around 19 s into playback. Qwen ASR / Index services were absent; verified their retry message only. |
| Moments | Saved during playback, switched sources, searched a note, checked the retained frame and quote and the two export choices. Text and SRT payloads are covered by tests, not by imports in other apps. |
| Render and review | Mismatched streams refused fast copy. Precise render produced a 19 s, 1280×720 output. Its first subtitle from the second file started at 7.100 s. A compatible copy retained 640×360. Compared both with linked playback and muted B. |
| Direction | Qwen3 selected a 2.1 s quote with a source and reason for a 7 s brief. The previous 12 s reel remained until explicit replacement. Rendered and reopened the 2.1 s output. Rapid edits to all three fields respected an 8 s limit on retest. |
| Layout | At 1280×720, the video measured 1238×488, or 812×460 next to the rail. System fullscreen was denied by the embedded host; the fallback filled 1280×720 and Escape restored the original size. A 390 px viewport stacked the rail without horizontal overflow. Native PiP was not verified. |

The independent first-view review passed at 1440×900, 1280×720 and
390×844. The static action check cannot see the OS chooser. Actual file and
directory chooser events and mounted media were verified separately.
The shared editor background is unchanged.

Reproduce the checks with `moon check --target native` and
`moon test --target native --strip -j 3` at the root (373 passed in the
working tree). Use the project's FFmpeg and ffprobe builds for the media
fixtures. In `ui/rabbita-mooncast`, run `moon check --target js`,
`moon test --target js --strip -j 3` (184 passed) and `npm run build`.
The native service format check passed. The full UI package format check
still reports legacy bridge formatting; the new Player files are formatted.
