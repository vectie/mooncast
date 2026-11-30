# Mooncast Studio for Android

Mooncast opens Studio, Cut Editor, Player, and Client Review from the same
Mooncast service used by the Lepusa app. The Android shell uses Loppia and Skia
for its host surface, and Android WebView renders the shared Rabbita screens.
On phones, Studio uses horizontally scrollable project and workspace lists.
The Cut Editor stacks its panes and supports touch in the graph and timeline.
Android's document picker opens media and saves downloads.

Connect to the HTTPS origin of your Mooncast service. Use **Open Client Review
link** to paste a review invitation. Android Back returns to the previous
workspace or opens the connection menu when there is no page history. Project
storage, FFmpeg, ASR, rendering jobs, and configured providers run on the
server. The separate [Mooncast Player](../player/README.md) can play local files
offline.

## Build

Keep the Mooncast and Loppia checkouts alongside each other. The shell requires
Loppia commit `28a55c1` or later, an ARM64 Skia build for Android, Android SDK
35, NDK r27c, CMake 3.22.1, Gradle 8.11.1, and JDK 17. Run from `mobile/studio`.

```sh
export LOPPIA_ROOT="$(cd ../../../loppia && pwd)"
export MOONBIT_SDK="$HOME/.moon"
export LOPPIA_APP_SOURCE="$PWD/_build/native/release/build/vectie/mooncast_mobile/mooncast_mobile.c"
# Set SKIA_ROOT and SKIA_LIBRARY_DIR to the Android build of Skia.
MOONBIT_NEW_NATIVE=0 moon build . --target native --release
gradle -p android :app:assembleDebug :app:assembleDebugAndroidTest
adb install -r android/app/build/outputs/apk/debug/app-debug.apk
```

## Run on a connected Android device

From the Mooncast repository root, build the shared screens and serve them from
an isolated local workspace.

```sh
npm --prefix ui/rabbita-mooncast install --no-package-lock
npm --prefix ui/rabbita-mooncast run build
MOONCAST_HOST=127.0.0.1 MOONCAST_PORT=4327 \
  MOONCAST_DATA_ROOT="${TMPDIR:-/tmp}/mooncast-android-dev" \
  MOONCAST_RABBITA_DIST="$PWD/ui/rabbita-mooncast/dist" \
  moon run cmd/studio --target native
```

In another terminal, run `adb reverse tcp:4327 tcp:4327` and enter
`http://127.0.0.1:4327` in the app. Loopback HTTP is available for local
development. Keep operator endpoints behind your deployment's access controls
when connecting to a server over HTTPS.

## Verify

From `mobile/studio`, install the test package and run against the isolated
test service. The test creates a synthetic Studio project and opens the
Editor, Graph, Review, and Player screens.

```sh
adb install -r android/app/build/outputs/apk/androidTest/debug/app-debug-androidTest.apk
adb shell am instrument -w dev.vectie.mooncast.test/dev.vectie.mooncast.studio.WorkspaceTest
```

To exercise Client Review, pass `-e review` with the full URL of an active
invitation to a synthetic build. The test loads its video and submits a
test annotation, so use an invitation created for this fixture.
