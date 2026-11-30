# Mooncast Player for Android

Open a local audio or video file using Android’s file picker. The player supports play, pause, replay, five-second skips, scrubbing, and mute. The included **Light Study** clip lets you try playback before opening a file.

Android’s media stack decodes and plays the source. Video uses a native surface. A background decoder measures peaks from the first audio track, and MoonBit draws the seekable waveform with Loppia and Skia. Clips without a waveform retain the seek bar. The player pauses when backgrounded or when another app takes audio focus.

This Android package covers local playback. Mooncast’s Studio, Editor, and client review workflows are available through their existing desktop and web entry points.

## Build

Keep the Mooncast and Loppia checkouts alongside each other. Use a Loppia revision with `native.mount`, Android SDK 35, NDK r27c, CMake 3.22.1, Gradle 8.11.1, JDK 17, and a matching ARM64 Android Skia build. Run the build from `mobile/player`.

```sh
export LOPPIA_ROOT="$(cd ../../../loppia && pwd)"
export MOONBIT_SDK="$HOME/.moon"
export LOPPIA_APP_SOURCE="$PWD/_build/native/release/build/vectie/mooncast_player/mooncast_player.c"
# Set SKIA_ROOT and SKIA_LIBRARY_DIR to the Android build of Skia.
MOONBIT_NEW_NATIVE=0 moon build . --target native --release
gradle -p android :app:assembleDebug :app:assembleDebugAndroidTest
adb install -r android/app/build/outputs/apk/debug/app-debug.apk
```

Regenerate the included H.264/AAC media fixture with FFmpeg if needed.

```sh
moon run --target native demo.mbtx -- "$PWD/android/app/src/main/res/raw/light_study.mp4"
```

## Verify

```sh
moon test . --target native
adb install -r android/app/build/outputs/apk/androidTest/debug/app-debug-androidTest.apk
adb shell am instrument -w dev.vectie.mooncast.player.test/dev.vectie.mooncast.PlaybackTest
```

The instrumentation opens Light Study through the player controls, observes changing video pixels and an audio-derived waveform, and verifies pause, seeking, mute, replay, and backgrounding. Its first-frame timing comes from Android’s media callback. Playback formats depend on the Android device’s media stack.

The ARM64 Android 15 emulator played the included H.264/AAC clip and a WAV selected through Android’s file picker. The emulator recording contains both the video output and soundtrack. Sample launch reached the first media-frame callback in roughly 0.5–0.7 seconds across the observed runs. Physical-device timing is pending.
