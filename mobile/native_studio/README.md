# Mooncast Native Preview

This Android, iOS, and HarmonyOS app uses Loppia and Skia to render Mooncast's
workspace. It connects directly to the same Mooncast service as the desktop
app. The hosts provide the system keyboard, network transport, and media
playback. Use the preview package to try the native workflows alongside the
current app.

The preview covers project browsing and creation, the production gates,
episode and scene navigation, episode ledgers, creative drafts and approvals,
delivery build summaries, timeline edits (move, trim, split, undo, and redo),
timeline exports, and Client Review playback, timecoded notes, and exact-build
decisions. The app uses the existing service routes and their revision and
build bindings.

Keep Mooncast and Loppia alongside each other and use Loppia commit
`f9ba931` or later. From this directory, generate the shared application.

```sh
export LOPPIA_ROOT="$(cd ../../../loppia && pwd)"
export MOONBIT_SDK="$HOME/.moon"
export LOPPIA_APP_SOURCE="$PWD/_build/native/release/build/vectie/mooncast_native/mooncast_native.c"
MOONBIT_NEW_NATIVE=0 moon build . --target native --release
moon test --target native
```

Set `SKIA_ROOT` and `SKIA_LIBRARY_DIR` to the archive for the chosen target.
Use the SDK and signing instructions in the
[mobile build guide](../studio/README.md) with this directory's `android`,
`ios`, or `harmonyos` project. Start the Mooncast service and enter its
HTTPS origin. For emulator development, forward the service port and enter
the loopback origin. Set `MOONCAST_API_ONLY=1` when starting `cmd/studio` to run
the service without desktop UI assets.


## HarmonyOS descriptors

DevEco reads the project descriptors before the first build. Keep the generated
entrypoints and type declarations in the project. Edit the typed manifest in
`scripts/harmony_contracts.mbtx` when changing the native bridge and run
`moon run scripts/harmony_contracts.mbtx` from the repository root.
Run `moon run scripts/harmony_contracts.mbtx -- --check` to verify them.

