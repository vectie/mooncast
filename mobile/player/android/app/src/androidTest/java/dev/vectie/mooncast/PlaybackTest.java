package dev.vectie.mooncast;

import android.accessibilityservice.AccessibilityService;
import android.app.Activity;
import android.app.Instrumentation;
import android.content.Intent;
import android.graphics.Bitmap;
import android.os.Bundle;
import android.os.SystemClock;
import android.view.InputDevice;
import android.view.MotionEvent;
import android.view.View;
import java.util.Locale;
import java.util.concurrent.atomic.AtomicReference;
import java.util.function.Supplier;

public final class PlaybackTest extends Instrumentation {
  @Override
  public void onCreate(Bundle args) {
    super.onCreate(args);
    start();
  }

  @Override
  public void onStart() {
    Bundle result = new Bundle();
    try {
      var launch = new Intent(Intent.ACTION_MAIN)
          .setClassName(getTargetContext(), PlayerActivity.class.getName())
          .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TASK);
      PlayerActivity player = (PlayerActivity) startActivitySync(launch);
      waitForIdleSync();
      PlayerScreen screen = player.screen();
      long tappedAt = SystemClock.uptimeMillis();
      tap(screen.sample, .5f);
      waitFor("native A/V preparation and first video frame",
          () -> player.playback().playing() && player.playback().width() == 960 && player.playback().renderedFrame());
      long firstFrame = SystemClock.uptimeMillis() - tappedAt;
      long firstPicture = picture(screen.preview);
      int start = onMain(() -> player.playback().position());
      SystemClock.sleep(1800);
      check(firstPicture != picture(screen.preview) && onMain(() -> player.playback().position()) - start > 1400,
          "Sample did not render video continuously.");
      check(hasWaveform(screen.timeline), "Decoded waveform was missing.");

      tap(screen.play, .5f);
      waitFor("pause", () -> !player.playback().playing());
      int pausedAt = onMain(() -> player.playback().position());
      SystemClock.sleep(380);
      check(Math.abs(onMain(() -> player.playback().position()) - pausedAt) < 120,
          "Position advanced while paused.");
      tap(screen.forward, .5f);
      waitFor("forward seek", () -> player.playback().position() > pausedAt + 4200);
      tap(screen.back, .5f);
      waitFor("backward seek", () -> Math.abs(player.playback().position() - pausedAt) < 800);
      tap(screen.seek, .83f);
      waitFor("touch scrub", () -> player.playback().position() > 9000);

      tap(screen.mute, .5f);
      check(onMain(() -> player.playback().muted()), "Mute control did not apply.");
      tap(screen.play, .5f);
      waitFor("completion", () -> player.playback().ended());
      tap(screen.play, .5f);
      waitFor("replay", () -> player.playback().playing() && player.playback().position() < 1250);
      if (!getUiAutomation().performGlobalAction(AccessibilityService.GLOBAL_ACTION_HOME)) {
        throw new AssertionError("Could not background player.");
      }
      waitFor("background pause", () -> !player.playback().playing());
      result.putString("stream", String.format(Locale.ROOT,
          "\nMOONCAST PLAYBACK PASS. First frame callback %d ms. "
              + "Waveform, pause, skip, scrub, mute, replay and background pause passed.\n",
          firstFrame));
      finish(Activity.RESULT_OK, result);
    } catch (RuntimeException | AssertionError error) {
      result.putString("stream", "\nMOONCAST PLAYBACK FAILED. " + error + "\n");
      finish(Activity.RESULT_CANCELED, result);
    }
  }

  private long picture(View preview) {
    int[] bounds = bounds(preview);
    Bitmap image = getUiAutomation().takeScreenshot();
    check(image != null, "Could not capture the video surface.");
    long hash = 0L;
    try {
      for (int y = 3; y < 7; y++) {
        for (int x = 1; x < 9; x++) {
          hash = hash * 31 + image.getPixel(bounds[0] + bounds[2] * x / 10,
              bounds[1] + bounds[3] * y / 10);
        }
      }
      return hash;
    } finally {
      image.recycle();
    }
  }

  private boolean hasWaveform(View view) {
    int[] rectangle = bounds(view);
    Bitmap screenshot = getUiAutomation().takeScreenshot();
    check(screenshot != null, "Could not capture the waveform.");
    try {
      int matches = 0;
      for (int x = 0; x < rectangle[2]; x += 2) {
        int color = screenshot.getPixel(rectangle[0] + x, rectangle[1] + rectangle[3] / 3);
        int green = (color >> 8) & 255;
        int blue = color & 255;
        if (green >= 68 && blue >= 105) {
          matches++;
        }
      }
      return matches > rectangle[2] / 12;
    } finally {
      screenshot.recycle();
    }
  }

  private int[] bounds(View view) {
    return onMain(() -> {
      int[] location = new int[2];
      view.getLocationOnScreen(location);
      return new int[]{location[0], location[1], view.getWidth(), view.getHeight()};
    });
  }

  private void tap(View view, float horizontal) {
    float[] target = onMain(() -> {
      int[] position = new int[2];
      view.getLocationOnScreen(position);
      return new float[]{position[0] + horizontal * view.getWidth(), position[1] + view.getHeight() / 2f};
    });
    long downTime = SystemClock.uptimeMillis();
    inject(downTime, target, MotionEvent.ACTION_DOWN);
    inject(downTime, target, MotionEvent.ACTION_UP);
  }

  private void inject(long downTime, float[] position, int action) {
    MotionEvent touch = MotionEvent.obtain(downTime, SystemClock.uptimeMillis(),
        action, position[0], position[1], 0);
    touch.setSource(InputDevice.SOURCE_TOUCHSCREEN);
    try {
      check(getUiAutomation().injectInputEvent(touch, true), "Could not inject touch.");
    } finally {
      touch.recycle();
    }
  }

  private <T> T onMain(Supplier<T> state) {
    var value = new AtomicReference<T>();
    runOnMainSync(() -> value.set(state.get()));
    return value.get();
  }

  private void waitFor(String description, Supplier<Boolean> state) {
    long until = SystemClock.uptimeMillis() + 6000;
    do {
      if (onMain(state)) {
        return;
      }
      SystemClock.sleep(35);
    } while (SystemClock.uptimeMillis() < until);
    throw new AssertionError("Timed out waiting for " + description);
  }

  private static void check(boolean valid, String message) {
    if (!valid) {
      throw new AssertionError(message);
    }
  }
}
