# Mooncast Studio for mobile

Mooncast opens Studio, Cut Editor, Player, and Client Review from the same
Mooncast service used by the Lepusa app. Loppia provides the workspace
surface. Android WebView, WKWebView, and ArkWeb render the shared Rabbita
screens on Android, iOS, and HarmonyOS respectively.
On phones, Studio uses horizontally scrollable project and workspace lists.
The Cut Editor stacks its panes and supports touch in the graph and timeline.
Use the platform document picker to open media and save downloads.

Connect to the HTTPS origin of your Mooncast service. Use **Open Client Review
link** to paste a review invitation. On Android the system Back action returns
to the previous workspace or opens the connection menu when there is no page
history. Use the native menu on iOS and HarmonyOS. Project storage, FFmpeg,
ASR, rendering jobs, and configured providers run on the server. The
separate [Mooncast Player for Android](../player/README.md) can play local
files offline.

## Build

Keep the Mooncast and Loppia checkouts alongside each other. Use Loppia
commit `28a55c1` or later, CMake 3.22.1 or later, and a Skia archive built for
the target SDK. Generate the shared native app from `mobile/studio`.

```sh
export LOPPIA_ROOT="$(cd ../../../loppia && pwd)"
export MOONBIT_SDK="$HOME/.moon"
export LOPPIA_APP_SOURCE="$PWD/_build/native/release/build/vectie/mooncast_mobile/mooncast_mobile.c"
# Set SKIA_ROOT and SKIA_LIBRARY_DIR to the Android build of Skia.
MOONBIT_NEW_NATIVE=0 moon build . --target native --release
```

### Android

Use Android SDK 35, NDK r27c, CMake 3.22.1, Gradle 8.11.1, JDK 17, and
ARM64 Android Skia. The debug app targets Android 9 and later.

```sh
gradle -p android :app:assembleDebug :app:assembleDebugAndroidTest
adb install -r android/app/build/outputs/apk/debug/app-debug.apk
```

### iOS

Select a device Skia archive and an Xcode installation with the iOS SDK.
For a simulator build, use a simulator Skia archive and set the sysroot
to `iphonesimulator`.

```sh
cmake -S ios -B ios/out -G Xcode \
  -DCMAKE_SYSTEM_NAME=iOS -DCMAKE_OSX_SYSROOT=iphoneos \
  -DCMAKE_OSX_ARCHITECTURES=arm64 -DCMAKE_OSX_DEPLOYMENT_TARGET=17.0
cmake --build ios/out --config Release --target Mooncast
```

Set your signing team in Xcode to install on a physical device.
For an unsigned simulator bundle, run
`codesign --force --sign - Mooncast.app` and
`xcrun simctl install booted Mooncast.app`.

### HarmonyOS

Use DevEco Studio with the HarmonyOS 6.0 SDK and ARM64 HarmonyOS Skia.
Prepare the font and build the `entry` module in DevEco Studio or Hvigor.

```sh
raw=harmonyos/entry/src/main/resources/rawfile
mkdir -p "$raw"
cp "$LOPPIA_ROOT/native/assets/NotoSans.ttf" "$LOPPIA_ROOT/native/assets/NotoSans-OFL.txt" "$raw/"
cd harmonyos
ohpm install --all
cd entry
ohpm install --all
cd ..
hvigorw assembleHap --mode module -p product=default -p buildMode=debug --no-daemon
```

Configure a device signing profile for Huawei hardware.

## Run against a local service

From the Mooncast repository root, build the shared screens and serve them from
an isolated local workspace.

```sh
moon update
npm --prefix ui/rabbita-mooncast install --no-package-lock
npm --prefix ui/rabbita-mooncast run build
MOONCAST_HOST=127.0.0.1 MOONCAST_PORT=4327 \
  MOONCAST_DATA_ROOT="${TMPDIR:-/tmp}/mooncast-android-dev" \
  MOONCAST_RABBITA_DIST="$PWD/ui/rabbita-mooncast/dist" \
  moon run cmd/studio --target native
```

In another terminal, run `adb reverse tcp:4327 tcp:4327` and enter
`http://127.0.0.1:4327` on Android. Use `http://localhost:4327` in the iOS
simulator. An OpenHarmony emulator can forward the same port through
`hdc rport tcp:4327 tcp:4327`. Loopback HTTP is available for development.
Keep operator endpoints behind your deployment's access controls when
connecting to a server over HTTPS.

## Android integration test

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

To exercise the Editor timeline, run the same test against a service with an
existing editor project. The native acceptance fixture
`studio_service/episode_acceptance_wbtest.mbt` creates one in the directory set
by `MOONCAST_LEDGER_FIXTURE_ROOT`.

## Verification

- The Android 15 ARM64 emulator passed the project-free and existing-project flows, system Back, Client Review video and timecoded annotations, local media playback, and an export saved through the system picker. The saved file matched the server bytes. All ten Studio workspaces fit the 412 CSS-pixel viewport with a populated test project.
- The iPhone SDK build and iPhone simulator launch passed. The simulator loaded the Studio screen from a local Mooncast service.
- The public API 20 OpenHarmony package ran Studio and Cut Editor on the ARM64 phone emulator. A touch drag moved a graph node and marked the draft dirty. Huawei DevEco packaging needs the complete vendor SDK. The local SDK is missing a required component.

## HarmonyOS descriptors

DevEco reads the project descriptors before the first build. Keep the generated
entrypoints and type declarations in the project. Edit the typed manifest in
`scripts/harmony_contracts.mbtx` when changing the native bridge and run
`moon run scripts/harmony_contracts.mbtx` from the repository root.
Run `moon run scripts/harmony_contracts.mbtx -- --check` to verify them.
