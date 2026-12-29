# Mooncast project handoff

## Keeping the portable player and caption imports reproducible

Edit the player under `ui/rabbita-mooncast/screening_player`. Rebuild it with
`moon run scripts/build_screening_player.mbtx` before testing native exports.
The native prebuild embeds the checked-in compiler output. An unchanged
artifact can hide a broken player change. Use the script's `-- --check` mode
and run `npm --prefix ui/rabbita-mooncast run test:screening` to cover both.
Caption mappings use UTF-8 byte offsets. MoonBit option values in untyped JSON
can serialize as arrays, so emit optional TTML fields as a scalar or null.
The fixture hashes in `editor/caption_import` cover the complete draft and report.

## Player draft output frame — fixed 2026-12-13

On `37fc3f2`, changing only the frame did not save the draft. Reopening
a square cut and exporting again yielded the original 640×360 dimensions.
Player now saves `shape` alongside the assembly fields under the same source
key. Frame changes are undoable and clear the previous download link.
Older drafts without a frame open at Original size. In Review exports,
select the desired version and use Restore this edit even if only the frame
differs. The saved version and its review notes remain intact.

Verified by reloading Player, reopening two synthetic sources and exporting
again at 1080×1080, 720×1280, 1280×720 and original size. Verify the new
MP4 dimensions directly alongside playback of the selected version.

## Player creation — 2026-12-13

See [eight creation slices](PLAYER_CREATION.md). The browser and service
hash the same ordered 4 MiB chunks. In async/fs, write_file defaults to
CreateOrTruncate even with append=true; use OpenOrCreate or the last block
replaces all previous blocks and the final verification fails with ReaderClosed.
The native HTTP host has a separate request limit from route dispatch. Exercise
both through the real browser with a file larger than one chunk. A direct
service test using a small file cannot catch either problem.

## Player to edit: compatibility boundaries — 2026-12-13

The [product review](MOONCAST_PRODUCT_REVIEW_2026-12-13.md) is a proposal.
The 44-clip concat succeeded, but its 7,924-second HEVC output is about
729 MiB. Do not use the ordinary 64 MiB intake as its return path. The
desktop intake drawer does not list video even though the domain handles
that role. Player's Back to editing changes the lens, not the source binding.
CaptionDraft, transcript reel timing, caption mux and offline screening have
separate two-hour limits; screening also requires H.264. Segmenting speech
recognition alone does not fix downstream export. Test a selection beyond
02:00:00, including source-to-output timing, on the target installation.
Live playback windows deliberately drop backlog and cannot prove full coverage.

## Loppia-rendered mobile preview

`mobile/native_studio` renders the workspace directly in Loppia. Keep
the view and reducer shared. The platform adapters send HTTPS requests and
return replies on the owning UI thread, and provide the system keyboard and
media playback. Use the preview app identifier while the remaining workflows
are being ported. Start `cmd/studio` with `MOONCAST_API_ONLY=1` to serve
native clients without building the Rabbita distribution. The iOS
integration workflow launches this mode and checks that the simulator
renders a seeded project.

Client Review projects return a relative `master` media URL. Resolve it
under the exact `/api/client/{token}/` namespace. Timeline clips use
`start_tick` and `duration_ticks` in the editor snapshot. Writes bind the
loaded editor revision. Creative writes bind both the project revision and
the current artifact version and digest. The Client Review decision receipt
must match the portal, master, and delivery build. The server expires the
exact invitation when a reviewer rejects or requests changes.

Overview uses the Loppia design package with Mooncast's surface colors and
MoonVis icon paths. The next step follows the first unfinished production
gate. Keep server stage and gate state distinct. Use native text measurement
for multi-line card sizing, since estimates can leave an empty line or cut
off a long title. CI renders a seeded draft on Android and iOS against the
API-only service.

The Cut Editor keeps the timeline and the clip inspector in the same workspace.
On phones, Previous and Next in the inspector are alternatives to tapping
clips that occupy only a few pixels at the fit-to-timeline scale. Client Review
keeps playback, timecoded annotations, and delivery decisions on the same exact
build. The UI and reducer both respect the invitation's annotation scope and
closed state. Project browsing, creation, Creative, Delivery, and the episode
graph and ledger use the same Loppia type, surface, and control roles.

## Mobile Studio shells

The Studio shells under `mobile/studio` use Loppia's hosted rectangle for
Android WebView, WKWebView, and ArkWeb. Keep the initial Android viewport
measured while hidden so WebView can prepare its first frame. Android 13 and
later require the manifest opt-in for the app's system Back callback.
The shared Rabbita UI is served by Mooncast. Update the service bundle when
shipping shared UI changes. The private Loppia iOS workflow uses a freshly
updated MoonBit registry index before compiling and serving the shared screens.

Set `escape=true` on shared Rabbita anchors that navigate to another entry
point, scroll to a fragment, or download a file. The three Mooncast entry
points mount independently. The current Rabbita link handler otherwise
prevents some of these navigations on click.

## Native Android Player

The Android player is a nested MoonBit workspace under `mobile/player`. Its
workspace includes the sibling Loppia checkout. The portable C output is
`_build/native/release/build/vectie/mooncast_player/mooncast_player.c` relative
to the mobile workspace. The native Android target links NDK `log` because
the Android Skia archive uses that library.

Android 28 lacks the `MediaFormat.getInteger(key, fallback)` overload. Check
for the key before reading optional PCM encoding. The waveform worker stays
independent of playback, and a decoder timeout leaves seeking available.

## MoonBit formatting scope

With the current MoonBit toolchain, `moon fmt` can rewrite additional files in
the enclosing UI module even when explicit file paths are supplied. Capture the
working-tree status before formatting, review the complete diff afterward, and
restore only files that were clean before the command. Never discard existing
user changes while removing formatter-only churn.

## Studio production bundle baseline

The 2026-11-23 Studio UI build produces a 1,004.42 kB JavaScript chunk
(170.59 kB gzip) and a 24.03 kB stylesheet (5.70 kB gzip). Vite continues to
warn that the Studio chunk exceeds 500 kB. The shell rebuild added about
1.46 kB of raw JavaScript and 4.74 kB of raw CSS over the preceding baseline.
Future feature work should split Studio workspaces by route or feature instead
of growing the initial bundle indefinitely.

## Local caption preview and playback controls

The editor now opens on its playback lens. Playback speed (0.5 to 4 times)
changes monitoring only. Preview quality changes the canvas resolution. Export
resolution sets the actual export dimensions to 720p, 1080p, or 4K.

Local caption preview uses whisper.cpp and the bundled FFmpeg. Configure
`MOONCAST_WHISPER_BIN` (default `/opt/homebrew/bin/whisper-cli`) and
`MOONCAST_WHISPER_MODEL` (default `.tools/whisper/ggml-base.bin`). The multilingual
base model was downloaded locally for verification and is ignored by Git.
Inference sends no audio to external services.

Live mode processes up to eight seconds from the first audible audio track.
Solo a dialogue or voice track when other audio tracks overlap. Source windows
respect clip in/out boundaries. Responses are associated with project, revision,
source, position, and translation mode. Requests run one at a time. These are
chunk previews with processing latency, not synchronized word captions or a
saved/exported subtitle track. Whisper translation currently targets English.
Full-track caption creation, editable cue persistence, and other target
languages remain follow-up work.

The native regression can run real inference with
`MOONCAST_LOCAL_CAPTION_TEST_AUDIO` pointing to a local speech WAV. It imports
that file into an isolated editor project, places it on the timeline, and calls
the same HTTP route as the browser. `MOONCAST_LOCAL_CAPTION_TEST_ROOT` optionally
sets that isolated data directory. The running local review server uses
`/tmp/mooncast-player-ui` and contains synthetic test speech only.

## Standalone Player and installed Mac app

Player is a distinct lens after Review, with a Studio shortcut and the direct
route `/apps/mooncast/editor/player`. Local media uses object URLs and needs no
project or upload. The installed `/Applications/Mooncast.app` serves its bundled
UI and native service on port 4312. Keep it independent of development on 4302.
The bundle includes FFmpeg, Whisper, its GGML backends, and the base model.

Lepusa's shell entry point originally launched a differently named window
process. Native automation could see the app but could not find its window.
The adjacent Lepusa checkout now supports argument-free bundled runtime launch
(`cmd/runtime/main.mbt` and its package imports). Mooncast's
`scripts/finalize_macos.mbtx` installs that runtime as the declared native entry
and ad-hoc signs the bundle. Build the updated Lepusa runtime before packaging.
The finalizer alone is insufficient with the old runtime. Build instructions
are in `docs/mooncast-lepusa-release.md`.

The preparation/finalization `.mbtx` scripts use async 0.19.4 and must run with
`--target native` on the current toolchain. GGML plugins need their dylib load
paths rewritten as well as the CLI. Rewriting only the CLI leaves Homebrew
dependencies in an otherwise portable bundle. Packaged inference sets
`GGML_BACKEND_PATH` explicitly to the bundled plugin directory.

On 2026-11-23, the installed app was opened through LaunchServices, its Studio
Player link opened the distinct Player tab, the macOS file picker selected a
synthetic five-second H.264/AAC MP4, and the native WKWebView displayed video
with its Pause control active. The same bundled route also passed browser
playback verification. The build is local/ad-hoc signed, not notarized for
public distribution.

Do not merge a new Mach-O-entry bundle over a previous shell-entry installation
with `ditto`: obsolete `CodeDirectory`, `CodeRequirements`, and `CodeSignature`
files can survive in `Contents/_CodeSignature`, making strict verification fail.
Install into a fresh destination or preserve/remove those obsolete files, then
run `codesign --verify --deep --strict` on the installed app as well as the build.

## Caption and translation acceptance check — 2026-11-23

Tested the installed bundle's Whisper executable, GGML libraries and base model
through the actual local-caption service route, using generated Mandarin speech:
`你好，今天我们测试字幕。我们可以把中文翻译成英文。`
The WAV is 5.057 seconds, and the registered timeline clip spans eight seconds.
An isolated service/project on port 4313 served the installed production UI, so
no existing user project was changed. The native Player on 4312 was inspected
separately and has no caption or translation controls yet.

Results:

- Mandarin transcription returned `你好,今天我们测试字母,我们可以把中文翻译成英文。`
  It recognizes speech but confuses `字幕` with its homophone `字母`.
- English translation returned `Hi, today we test字母, we can turn the Chinese翻译成英文`.
  This fails an English-only acceptance check. Enabling translation is not proof
  that the model produces a complete usable translation.
- First measured service transcription took 11,287 ms. Subsequent Mandarin
  transcription/translation took 578/414 ms. English speech took 439/412 ms.
  These are observations on this machine, not guaranteed latency bounds.
- With live mode enabled and timeline playback active, the browser displayed
  Mandarin text after 1,691 ms and translated text after 1,654 ms on warm runs.
  The whole chunk appears together below the monitor, without cue/word timing.
  At the end of the clip it disappears because there is no active source.
  Seeking back restores the cached result. Live mode also runs while paused.
- The English fixture passed both inference modes. The Mandarin fixture passed
  transcription but failed the stronger translation check (one of two tests
  failed). This is an unresolved product-quality issue, not a passing release
  qualification. No larger model, target-language selector, streaming worker,
  exported caption track, or standalone Player integration was implemented as
  part of this testing request.

The opt-in real-model regression now runs both modes, prints elapsed time and
text, validates SRT output, and rejects retained CJK ideographs in an English
translation. Supply `MOONCAST_LOCAL_CAPTION_TEST_AUDIO`, optionally
`MOONCAST_LOCAL_CAPTION_TEST_EXPECT_SOURCE` and
`MOONCAST_LOCAL_CAPTION_TEST_EXPECT_TRANSLATION` (both default to `moon`). Use
`LEPUSA_APP_DIR=/Applications/Mooncast.app/Contents` to test the bundled runtime
and model. Run `moon test studio_service/local_captions_wbtest.mbt --target native
--strip -j 2`. Without an audio fixture, the real-inference test returns early.
Ordinary test-suite success must not be presented as model acceptance.

## Cluster Mac installation and Vectie models — 2026-11-24

Installed MoonDesk `7fd15d83`, Mooncast `7ebe514`, and MoonGate `ebf4e1a` in
`/Applications` on the M4/16 GB cluster Mac `192.168.2.195`, reached through the
cluster SSH management host. All installed bundles passed strict deep signature
verification, launched through LaunchServices, and returned healthy service
responses (Desk 4201, Mooncast 4312, Gate 15721). These are local/ad-hoc builds,
not notarized releases. Existing data was preserved. Previous Desk/Gate bundles
and the installation receipt are under
`/Users/jiaanguo/moonsuite-install-20261124/` on that Mac.

The Mac runs macOS 15.7.3. Local native builds and Homebrew Whisper targeted
macOS 26 and could not be used unchanged. Rebuild the app services and Lepusa
runtime with `MACOSX_DEPLOYMENT_TARGET=15.0`, verify Mach-O minimum versions,
and build static Whisper with embedded Metal kernels and system frameworks.
MoonGate was built from isolated clean HEAD to exclude unrelated worktree edits.
MoonDesk's MoonFlow dependency and Lepusa runtime used the existing workspace.
MoonGate's registry dependency required the existing cache plus `--frozen` with
this toolchain. Do not silently change dependency versions to unblock packaging.

All model weights are on `/Volumes/Vectie/MoonSuite/models` (about 3.9 GB):

- `Qwen3-ASR-1.7B-Q8_0.gguf` and its required
  `mmproj-Qwen3-ASR-1.7B-Q8_0.gguf`, from ModelScope
  `ggml-org/Qwen3-ASR-1.7B-GGUF`.
- `Index-Translate-2B.Q5_K_M.gguf`, from ModelScope
  `IndexTeam/Index-Translate-2B-GGUF`.
- `ggml-base.bin`, retained for Mooncast's existing Whisper path. The remote
  bundle's `LSEnvironment.MOONCAST_WHISPER_MODEL` points to this external file.
  Its bundled model directory was omitted. Keep Vectie mounted to use models.

The three downloaded GGUF files were SHA-256 verified against ModelScope
metadata. A receipt with sources and hashes is beside them. Official
llama.cpp `b12669` is installed in the user's MoonSuite Application Support
directory. Two user LaunchAgents serve ASR on loopback port 18731 and text
translation on 18732. Both use Metal, one slot, and 4096-token contexts. CORS
is restricted to the installed apps' three loopback origins. They are not
public/LAN endpoints. Initial model loading/Metal compilation took minutes.
Wait for `/health` to report `ok` before treating the port as ready. When replacing a
LaunchAgent, `bootout` may return before registration removal: wait for removal
before deciding whether to `bootstrap` the replacement.

On the synthetic 5.057-second Mandarin fixture used above, warm Qwen ASR
returned the correct 字幕 text in 0.402 s. Index translated it into complete
English in 0.336 s: “Hello, today we're testing the subtitles. We can translate
Chinese into English.” These warm synthetic observations are not live-caption
latency guarantees. After restarting with restricted CORS, both services again
reported healthy. The same ASR test took 0.662 s without a prompt-cache hit.
Chinese-to-French and Chinese-to-Japanese smoke checks returned complete
target-language sentences in 0.564 s and 0.403 s. Other speech languages and
long-form quality were not tested. Qwen's transcription response contains
`language Chinese<asr_text>` before the text. A future adapter must parse this
metadata instead of displaying it as caption content. Static Whisper ran with
the external base model, but still confused 字幕 with 字母.

**Installation is not product integration.** Mooncast still uses its existing
Whisper chunk-preview backend. The standalone Player still has no caption or
translation controls. No Qwen/Index adapter, target-language UI, timed caption
track, or live end-to-end acceptance has been implemented by this deployment.
Desk and Player screens were verified over SSH-forwarded browser connections.
Gate serves its UI successfully at its native origin. The alternate forwarded
port is correctly rejected by its authority checks. Do not weaken that check
just to permit a verification tunnel. Remote native window interaction was
not verified from this machine.

## Four-product UI and transparent icon pass — 2026-11-24

Mooncast now consumes the canonical MoonSuite website mark (copied from
`../vectie.github.io/logos/mooncast.svg`) in both Studio and Editor. Its Lepusa
manifest declares `assets/mooncast.icns`, generated from the padded macOS SVG.
All four apps now use their own recognizable mark in the same visual family,
not one indistinguishable icon copied onto every product.

Quick Look's thumbnail renderer flattened outer icon padding to opaque white.
Checking `hasAlpha` did not detect this. The MoonBit generator
`scripts/generate_macos_icon.mbtx` uses `rsvg-convert` without a background,
resizes all ten icon representations, and rejects nonzero corner alpha. It
requires rsvg-convert, ffmpeg, sips and iconutil on PATH. All four corner pixels
at every icon size passed for Desk, Mooncast, Gate and Proj. The installed ICNS
hashes match these independently regenerated outputs. No white padding remains.

Player no longer shows project selectors, revision/draft status or editing-only
publication warnings. Empty Editor shows one explicit Create creative workspace
action instead of empty filters and inactive clip controls. The existing
OpenProject effect still owns creation, no second workflow was introduced.
Error/retry states and Graph/Review project controls remain separate. Tests
retain the local Player file across project changes and cover the first-edit
surface. Full UI JS suite: 164 passed. Production build passes. The existing
large Editor/Studio chunk warnings remain, so no startup improvement is claimed.

Working style/UI/UX guidance was verified across all four repositories: Desk
and Mooncast already matched. Gate and Proj received the missing sections with
local style paths. Gate's native suite passed 1,209 tests. Desk UI 839. Proj UI
536 with its required plan fixture directory. A failed first pass exposed the
missing fixture environment, not a product regression. Generated interfaces
were reviewed, and formatter-only churn outside changed UI files was removed.
For individual files prefer `moonfmt -w` over module-wide `moon fmt`.

The four signed macOS 15 apps and rebuilt resources are installed on the Mac.
Rollback bundles and receipts are in the remote user's
`moonsuite-install-20261124` directory. Existing projects, Books, databases,
credentials and external model storage were preserved. Remote native windows
can outlive SIGTERM after their services stop. Verify process exit before
replacement. This pass changes presentation and first-use navigation, not
caption-model integration, provider binding, database setup, or every advanced
workflow's acceptance. Direct remote WKWebView interaction remains unverified.

Final browser checks covered the installed resource paths, Player ↔ Editor,
Desk's empty-name/ID availability and one-row destination bar, product search
and read-only selection, collapsed assessment groups, and Gate's next-action
route to App Bindings. No binding/configuration or company transaction was
submitted. Gate's 375px navigation now scrolls locally without horizontal page
overflow (document width 375px). Other desktop screens were checked at 1280px.
Remaining existing mixed-language labels and advanced workflow acceptance are
not represented as completed by this focused presentation pass.

### Cluster Launchpad follow-up

The installed ICNS hashes were rechecked on 192.168.2.195 and still match the
transparent outputs. LaunchServices had indexed staged/rollback `.app` copies
and old disk-image paths. Launchpad's read-only database inspection found an
extra MoonGate entry bookmarked to `backups/MoonGate.app` and two MoonDesk
entries bookmarked to `/Applications/MoonDesk.app`. Unregistered only these
products' noncanonical copies, touched and force-registered the four canonical
`/Applications` bundles, and restarted the user's Dock. LaunchServices now
lists only the four canonical apps. Launchpad still retained its duplicate
database rows at the follow-up check. Do not claim that unregistering alone
removed them or that its rendered icons were visually verified. Requested a
cluster Launchpad screenshot. No Launchpad database reset, layout deletion,
backup removal, app-data change or local-Mac installation was performed.
The icon artwork remains the same family. Transparency changes outer padding,
not the intentional dark face or white product glyph.

The user's MoonDesk follow-up exposed a missed padding mismatch: its macOS SVG
was full-bleed despite passing transparent-corner checks. Corrected it to the
same 1024px/inset geometry as the other three icons, regenerated the ICNS and
installed it on the cluster Mac using the new `AppIcon-padded-20261124` basename
to invalidate the prior icon cache key. Strict signing verification passes.
Preserved the entire prior Desk bundle with a `.bundle` backup suffix to avoid
creating another registered `.app`. The decoded final ICNS was visually checked.
Do not substitute corner transparency for silhouette/inset verification or
claim remote Launchpad visual acceptance without confirmation.

## Standalone Player captions — 2026-11-25

Player now has a visible Live captions toggle, translation-language selector,
local processing state and retryable errors beside playback controls. Captions
and translations are overlaid above the video controls. The Player-only width
override removes the editing workspace's 1120px minimum on narrow windows.
The empty-state grid also needs an explicit shrinkable column to wrap its copy.

The browser samples the playing media element, not the microphone or a complete
file decode, and submits bounded mono PCM16 WAV windows to
`POST /api/player/captions`. One inference request stays in flight, with only
the latest next window retained. Seeking, playback-rate changes, file changes,
translation changes and stopping invalidate text. Late replies release the
request slot without painting old results. Local-file caption state survives
project switches. Leaving Player or replacing its file pauses the old media.
Old audio-processing graphs are disconnected when the media element changes.

The native route validates WAV sizes/header fields, limits concurrency, cleans
temporary audio, and calls only loopback Qwen ASR (18731) and Index Translate
(18732). No cloud provider or project intake is involved. Qwen metadata is
removed before display. Index requires its training-aligned Chinese translation
prompt and thinking disabled: the initial English instruction could be echoed
on short fragments. Keep `/api/player` in standard route-extension registration.
Testing the dispatch helper alone misses a public-route 404.

UI suite: 167 passed. Four backend checks passed with the real Mandarin fixture
enabled via `MOONCAST_PLAYER_CAPTION_TEST_AUDIO`, without that environment the
real-model test deliberately skips. Browser playback displayed Mandarin with
English and Japanese translations, including target switching. Direct endpoint
checks also passed French translation. The installed cluster app's served UI
then displayed French captions, and the 375px document width remained 375px.
These are chunk previews with roughly
four seconds of audio collection plus inference delay, not word-synchronized
streaming, saved subtitles, exported captions, or a full multilingual quality
qualification. Native video full-screen does not carry the HTML caption overlay.

For macOS 15 deployment use a fresh `--target-dir` as well as
`MACOSX_DEPLOYMENT_TARGET=15.0`. Reusing macOS 26 C-stub caches produced a missing
`posix_spawn_file_actions_addchdir` symbol despite a 15.0 Mach-O minimum. The
fresh build ran successfully on the cluster Mac before app replacement. The
cluster install retains original icon/model configuration, external Vectie
weights and application data. Signed rollback bundles and deployment evidence
are under `~/mooncast-player-install-20261125` on that Mac. Browser QA of the
served UI is not direct visual verification of the remote native WKWebView.

## MoonSuite source handoff — 2026-11-25

The user requested active product work on pushed main and direct source copies
on the cluster Mac's `/Volumes/Vectie/Codespace`. Preserve explicitly archived,
failed integration and disposable QA branches. Never publish private snapshot
branches or use `push --all`. MoonGate/MoonClaw have obsolete Gitee origins.
Their canonical GitHub remote is named `github`, not `origin`. MoonMini is the
Bunnia repository, and MoonStat shares MoonGate's Git storage.

Transfer committed main through independent shallow clones, not dirty working
directories or shared-object clones. Verify upstream commit, archive SHA256,
destination HEAD, branch, clean status and Git connectivity. Existing Codespace
projects, app bundles, models and runtime data remain untouched. MoonFish's raw
research outputs/UI trajectories and MoonRobo's local slicer result are not
source. MoonTown's active worktrees required preserving both handoff histories
and the newer coffee release-size ceiling during integration.

## Player workspace: media timing and local models

See [Player workspace](PLAYER_WORKSPACE.md). In Rabbita, a response that
replaces the keyed video can run before the new element mounts. Restoring
position on just the next animation frame lost the playhead during an audio
switch. Use the active element's captured `loadedmetadata` and keep explicit
queue seeks (including zero) distinct from ordinary file resume. An original
and its compatibility MP4 must share a source key, not a playback URL.

Do not bind a form field to a captured copy of the whole brief. Consecutive
events can arrive before the next paint: a source picker overwrote a newly
entered duration. Apply the single field to the current model in update.

Local Ollama cold load took about 35 seconds in the synthetic acceptance run,
longer than the Qwen ASR/Index timeout. The optional local Qwen3 path has its
own deadline. A live preview is sparse, even when audio is continuous. For a
complete pass select Generate transcript instead. File chooser automation can
report “nothing happens” on the transparent native input; verify the actual
chooser, mounted media and dimensions, not only the page's text delta.

## Cluster Player live latency — 2026-12-29

Built the service for macOS 15 in an isolated tree from main `783471f`
plus the live-caption changes. The cluster app uses the existing Lepusa
shell, tools, icon and external Vectie models. Verify the running process,
served Editor asset and executable hashes, not just the unchanged 0.2.3
bundle version. A clean checkout needs the approved binaries at
`.tools/ffmpeg/darwin_arm64` as well as the media environment variables.
Otherwise native Player/utility tests can fail to spawn the tools.

Both loopback services reported healthy before the first playback, but
Qwen died with SIGBUS in a 2 GiB file mapping on the first real request.
The launch agent recovered. On this installation of llama.cpp b12669 the
Qwen agent now uses `--load-mode none` to load weights from Vectie at startup
instead of relying on the file mapping at inference. The next four-second
WAV completed in 0.64 s. A healthy port alone is not an inference check.
The Index agent was not changed. Disk disconnection was not simulated.

Measure playback time when the source and translated lines first become
visible, not just model-server timing. Used the installed app's Player via
loopback forwarding, a local browser and two synthetic 1× clips without
sidecars. Inference ran on the cluster Mac. This does not measure the
remote native WKWebView. First-line times in seconds:

| Speech → target | Previous, both together | Installed source, 3 runs | Installed translation, 3 runs |
| --- | --- | --- | --- |
| English → Chinese | 5.41, 5.49 | 1.90, 1.81, 1.89 | 2.22, 2.06, 2.01 |
| Mandarin → English | 5.34 | 0.96, 0.98, 0.99 | 1.18, 1.23, 1.12 |

First lines are shorter now. For a better measure, compare each displayed
line with its own phrase end (FFmpeg silence detection at −38 dB). Across
three English and four Mandarin phrases, the source followed by about
0.46–0.70 s and translation by 0.67–1.02 s. Clear synthetic speech with
pauses and warm models is not a continuous-speech guarantee. Both versions
heard 字幕 as 字母 in 今天我们测试字幕, producing “letters.” Review before use.

Live ASR posts with translation off. The separate /api/player/translate
request must not hold the ASR slot. A target-only change keeps the active
speech window; resetting it lost half the next sentence in UI testing.
Guard translations by generation, interval and target. Clear the overlay
after sustained silence without clearing captured lines. Verified language
switching, seeking, partial draft retention and silence on the staged
build and both translation directions on the launched installation.
Rollback: the remote user's `mooncast-update.Dr9hme0x` directory holds
`previous.bundle` and the previous Qwen LaunchAgent plist.

## Player intelligence — follow-up, 2026-12-29

See [Player intelligence](PLAYER_INTELLIGENCE.md) for the eight paths and their
limits. Keep the unmodified local media host and the visual/chat endpoint
separate: LunaFlux in cfe65d9d targets CUDA. Its chat schema is usable from
MoonBit, but Qwen3-ASR, Index Translate and M4 Metal are not interchangeable
with a running LunaFlux service. Test text *and* image input on a real endpoint
before claiming that deployment. Qwen3-VL weights and projector for the M4
came directly from ModelScope. Verified SHA-256:

- Qwen3-VL-2B-Instruct-Q8_0.gguf: b7802e29f71a9e5b5e3f83f613df898a2204342dcea71a231ea501d481813c39
- mmproj-Qwen3-VL-2B-Instruct-Q8_0.gguf: 69066c8f279ec85ff48ab4059f6ebba0d2932ca57667f2bbdac7d9805bca9e7b

Regression fixtures worth keeping:

- Whisper -ml 1 -sow can emit an empty 10 ms onset before the first word.
  Parse each word block independently; do not weaken manual SRT import.
- A small VL model appended two neighboring phrases to one correction.
  Exclude the current line from its own context and reject pasted neighbors.
- Valid citation indices are not evidence. On a moon/night clip the model
  answered an unrelated football question with a country and valid IDs.
  Plain Ask must verify a literal excerpt. Summaries are generated drafts.
- A timecode was readable to VL but the optional English Tesseract executable
  returned non-empty noise on the same frame. Prefer the multilingual reading.
- A catalog collapsed by digest must also remember duplicate path stamps;
  otherwise a second copy is hashed in full on every 20 s folder tick.
- For the standalone app keep macOS 15 as the build floor with a fresh target
  directory. Compare the bundled service and hashed editor JS to the actual
  build, not just the bundle signature. A transparent file input looks inert to
  a viewport checker; exercise the real chooser before concluding it is broken.

## LunaFlux standalone listener · 2026-12-29

Installed Mooncast 5272a15 and LunaFlux 5f694c81f on the cluster M4. The
app's LSEnvironment selects MOONSUITE_LUNAFLUX_PORT=18730. A per-user
dev.vectie.lunaflux.local-inference LaunchAgent runs the loopback listener.
The GGUF workers and Vectie model locations did not change. Do not set
an audio route by reusing a possibly remote legacy vision URL. Check the
actual counters after LaunchServices opens the installation; launching a
test executable with explicit environment variables cannot verify the plist.

Installed Player via browser forwarding: English to Chinese first visible
source/translation at 1.97/2.38 s; Mandarin to English at 1.10/1.36 s.
Single synthetic warm runs at 1×, not direct observation of the remote
WKWebView. The 字幕/字母 error remains. For visual acceptance use the
installed binary with an isolated catalog to avoid changing watch folders.
The 12 s fixture read 00:00:06.000, and Ask identified the moon (source 0).
Rollback on the target Mac: mooncast-flux.bnn1s9mP/previous.bundle under
the signed-in user's home. Both app bundles passed strict verification.
