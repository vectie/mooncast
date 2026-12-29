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

## Verification

Use synthetic local files with different frame rates, audio and subtitles.
Keep model-dependent results separate from deterministic tests. Record the
actual desktop UI paths, observed outputs and remaining limits below.
