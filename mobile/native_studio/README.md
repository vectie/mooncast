# Mooncast Native Preview

This Android, iOS, and HarmonyOS app uses Loppia and Skia to render Mooncast's
workspace. It connects directly to the same Mooncast service as the desktop
app. The hosts provide the system keyboard, network transport, and media
playback. Use the preview package to try the native workflows alongside the
current app.

The preview covers project browsing and creation, the production gates,
episode and scene navigation, the episode ledger,
creative drafts and approvals, delivery build summaries, the editor project index,
timeline edits (move, trim, split, undo, and redo), and Client Review playback,
timecoded notes, and exact-build decisions. It uses the existing service
routes and the same revision and build bindings.

Keep Mooncast and Loppia alongside each other and use Loppia commit
`b317fa6` or later. From this directory, generate the shared application.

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

