---
version: 1
slug: "ui-rabbita-mooncast-editor-standalone-player-mbt"
primary_target: "ui/rabbita-mooncast/editor/standalone_player.mbt"
related_targets: []
---

## Direction contract

THESIS: Extend the existing Player. Video leads. Queue, moments and edits stay in reach without pushing playback off screen.

OWN-WORLD: Existing dark editor canvas, mint active controls, system type, compact 32px controls and thin dividers.

STORY: Open a folder, browse like one film, save a moment without stopping, revisit the quote, then cut or share it.

FIRST VIEWPORT: Existing MoonCast lens bar above one compact file row. Video dominates the center; transport sits at its edge. An optional right rail shares the height. On narrow screens the rail follows the video.

FORM: seed: none (pinned) “document this and implement all 8 phases” following the approved Player layout. User choice: “优先观看，按需展开侧栏”. Hover previews do not move the playhead. Quiet controls in playback.

FINISH: Ship for this existing Player extension. Reviewed 1440, 1280 and 390 px first views against the incumbent control hierarchy. No new design system or artwork. Loaded playback evidence and limitations are recorded in docs/project/PLAYER_WORKSPACE.md.
