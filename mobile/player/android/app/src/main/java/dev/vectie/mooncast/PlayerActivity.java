package dev.vectie.mooncast;

import android.app.Activity;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.content.res.Configuration;
import android.database.Cursor;
import android.media.AudioManager;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.provider.OpenableColumns;
import android.view.Surface;
import android.view.View;
import android.view.WindowInsets;
import android.widget.SeekBar;
import java.io.IOException;
import java.util.Locale;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;

public final class PlayerActivity extends Activity implements Playback.Listener, VideoPreview.Listener {
  private static final int OPEN_MEDIA = 1;
  private final Handler clock = new Handler(Looper.getMainLooper());
  private final ExecutorService workers = Executors.newSingleThreadExecutor(job -> new Thread(() -> {
    android.os.Process.setThreadPriority(android.os.Process.THREAD_PRIORITY_BACKGROUND);
    job.run();
  }, "Mooncast waveform"));
  private final Runnable ticker = this::tick;
  private final BroadcastReceiver unplugged = new BroadcastReceiver() {
    @Override
    public void onReceive(Context context, Intent intent) {
      playback.pause();
    }
  };

  private PlayerScreen screen;
  private Playback playback;
  private Uri source;
  private String label;
  private Future<?> waveform;
  private boolean requestedPeaks;
  private boolean unavailablePeaks;
  private boolean failed;
  private boolean autoplay;
  private boolean scrubbing;
  private long generation;

  @Override
  protected void onCreate(Bundle state) {
    super.onCreate(state);
    playback = new Playback(this, this);
    screen = new PlayerScreen(this, this);
    screen.layoutFor(wide(getResources().getConfiguration()));
    if (Build.VERSION.SDK_INT >= 30) {
      getWindow().setDecorFitsSystemWindows(false);
      screen.setOnApplyWindowInsetsListener((view, insets) -> {
        var safe = insets.getInsets(WindowInsets.Type.systemBars() | WindowInsets.Type.displayCutout());
        view.setPadding(safe.left, safe.top, safe.right, safe.bottom);
        return insets;
      });
    } else {
      screen.setFitsSystemWindows(true);
    }
    setVolumeControlStream(AudioManager.STREAM_MUSIC);
    screen.open.setOnClickListener(view -> openDocument());
    screen.sample.setOnClickListener(view -> openSample());
    screen.play.setOnClickListener(view -> {
      hideNotice();
      if (playback.playing()) {
        playback.pause();
      } else {
        playback.play();
      }
    });
    screen.mute.setOnClickListener(view -> {
      hideNotice();
      playback.toggleMute();
    });
    screen.back.setOnClickListener(view -> playback.seek(playback.position() - 5000));
    screen.forward.setOnClickListener(view -> playback.seek(playback.position() + 5000));
    screen.seek.setOnSeekBarChangeListener(new SeekBar.OnSeekBarChangeListener() {
      @Override
      public void onProgressChanged(SeekBar seek, int value, boolean fromUser) {
        if (!fromUser) {
          return;
        }
        if (scrubbing) {
          showTime(value);
        } else {
          playback.seek(value);
        }
      }

      @Override
      public void onStartTrackingTouch(SeekBar seek) {
        scrubbing = true;
      }

      @Override
      public void onStopTrackingTouch(SeekBar seek) {
        scrubbing = false;
        playback.seek(seek.getProgress());
      }
    });
    setContentView(screen);
    if (state != null && state.getString("source") != null) {
      open(Uri.parse(state.getString("source")), state.getString("label"), false,
          state.getInt("position"));
    } else {
      stateChanged();
    }
  }

  @Override
  public void onConfigurationChanged(Configuration configuration) {
    super.onConfigurationChanged(configuration);
    screen.layoutFor(wide(configuration));
  }

  private static boolean wide(Configuration configuration) {
    return configuration.orientation == Configuration.ORIENTATION_LANDSCAPE
        && configuration.screenWidthDp >= 560;
  }

  @Override
  protected void onStart() {
    super.onStart();
    var filter = new IntentFilter(AudioManager.ACTION_AUDIO_BECOMING_NOISY);
    if (Build.VERSION.SDK_INT >= 33) {
      registerReceiver(unplugged, filter, Context.RECEIVER_NOT_EXPORTED);
    } else {
      registerReceiver(unplugged, filter);
    }
  }

  @Override
  protected void onPause() {
    autoplay = false;
    playback.pause();
    clock.removeCallbacks(ticker);
    super.onPause();
  }

  @Override
  protected void onStop() {
    unregisterReceiver(unplugged);
    super.onStop();
  }

  @Override
  protected void onSaveInstanceState(Bundle state) {
    super.onSaveInstanceState(state);
    if (source != null && !failed) {
      state.putString("source", source.toString());
      state.putString("label", label);
      state.putInt("position", playback.position());
    }
  }

  @Override
  protected void onDestroy() {
    generation++;
    clock.removeCallbacks(ticker);
    workers.shutdownNow();
    playback.closeSource();
    screen.timeline.release();
    super.onDestroy();
  }

  private void openDocument() {
    Intent picker = new Intent(Intent.ACTION_OPEN_DOCUMENT)
        .addCategory(Intent.CATEGORY_OPENABLE)
        .setType("*/*")
        .putExtra(Intent.EXTRA_MIME_TYPES, new String[]{"audio/*", "video/*"});
    startActivityForResult(picker, OPEN_MEDIA);
  }

  private void openSample() {
    Uri sample = Uri.parse("android.resource://" + getPackageName() + "/" + R.raw.light_study);
    open(sample, getString(R.string.sample_title), true, 0);
  }

  @Override
  protected void onActivityResult(int request, int result, Intent data) {
    super.onActivityResult(request, result, data);
    if (request == OPEN_MEDIA && result == RESULT_OK && data != null && data.getData() != null) {
      open(data.getData(), getString(R.string.unknown_file), false, 0);
    }
  }

  private void open(Uri uri, String title, boolean play, int resumeAt) {
    long current = ++generation;
    if (waveform != null) {
      waveform.cancel(true);
    }
    source = uri;
    label = title;
    failed = requestedPeaks = unavailablePeaks = scrubbing = false;
    autoplay = play;
    hideNotice();
    screen.timeline.showPeaks(new byte[0]);
    screen.timeline.showProgress(0, 0);
    playback.open(uri, resumeAt);
    stateChanged();
    if ("content".equals(uri.getScheme())) {
      workers.submit(() -> refreshName(uri, current));
    }
  }

  private void refreshName(Uri uri, long current) {
    try (Cursor cursor = getContentResolver().query(uri,
        new String[]{OpenableColumns.DISPLAY_NAME}, null, null, null)) {
      if (cursor != null && cursor.moveToFirst()) {
        String name = cursor.getString(0);
        if (name != null && !name.trim().isEmpty()) {
          clock.post(() -> {
            if (current == generation) {
              label = name;
              screen.title.setText(name);
            }
          });
        }
      }
    } catch (RuntimeException ignored) {
      // Some document providers only support opening file contents.
    }
  }

  @Override
  public void stateChanged() {
    boolean ready = playback.ready();
    boolean video = playback.width() > 0 && playback.height() > 0;
    int duration = playback.duration();
    screen.show(source != null, failed, ready, video && playback.renderedFrame(),
        video, duration > 0);
    screen.preview.setVideoSize(playback.width(), playback.height());
    screen.preview.setKeepScreenOn(playback.playing());
    screen.title.setText(label);
    screen.description.setText(!ready ? getString(R.string.loading)
        : unavailablePeaks ? getString(R.string.waveform_unavailable)
        : video ? getString(R.string.video_dimensions, playback.width(), playback.height())
        : getString(R.string.audio_only));
    screen.play.setText(playback.playing() ? R.string.pause
        : playback.ended() ? R.string.replay : R.string.play);
    screen.mute.setText(playback.muted() ? R.string.unmute : R.string.mute);
    screen.seek.setMax(Math.max(1, duration));
    if (ready && !requestedPeaks && duration > 0) {
      requestedPeaks = true;
      readPeaks(source, duration, generation);
    }
    if (ready && autoplay) {
      autoplay = false;
      playback.play();
    }
    tick();
  }

  private void readPeaks(Uri uri, int duration, long current) {
    waveform = workers.submit(() -> {
      byte[] result;
      try {
        result = WaveformDecoder.decode(getApplicationContext(), uri, duration);
      } catch (InterruptedException cancelled) {
        Thread.currentThread().interrupt();
        return;
      } catch (IOException | RuntimeException error) {
        result = null;
      }
      final byte[] peaks = result;
      clock.post(() -> {
        if (current == generation && !failed) {
          if (peaks == null) {
            unavailablePeaks = true;
            stateChanged();
          } else {
            screen.timeline.showPeaks(peaks);
          }
        }
      });
    });
  }

  @Override
  public void failed() {
    failed = true;
    stateChanged();
  }

  @Override
  public void audioUnavailable() {
    screen.notice.setText(R.string.focus_unavailable);
    screen.notice.setVisibility(View.VISIBLE);
  }

  private void hideNotice() {
    screen.notice.setVisibility(View.GONE);
  }

  private void tick() {
    clock.removeCallbacks(ticker);
    if (!scrubbing) {
      int position = playback.position();
      screen.seek.setProgress(position);
      showTime(position);
    }
    if (playback.playing()) {
      clock.postDelayed(ticker, 125);
    }
  }

  private void showTime(int position) {
    screen.timeline.showProgress(position, playback.duration());
    setTime(screen.elapsed, position);
    setTime(screen.duration, playback.duration());
  }

  private static void setTime(android.widget.TextView label, int ms) {
    int seconds = Math.max(0, ms) / 1000;
    String next = seconds >= 3600
        ? String.format(Locale.ROOT, "%d:%02d:%02d", seconds / 3600, (seconds / 60) % 60, seconds % 60)
        : String.format(Locale.ROOT, "%d:%02d", seconds / 60, seconds % 60);
    if (!next.contentEquals(label.getText())) {
      label.setText(next);
    }
  }

  @Override
  public void surfaceChanged(Surface surface) {
    playback.setSurface(surface);
  }

  PlayerScreen screen() { return screen; }
  Playback playback() { return playback; }
}
