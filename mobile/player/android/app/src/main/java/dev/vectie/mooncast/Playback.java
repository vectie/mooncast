package dev.vectie.mooncast;

import android.content.Context;
import android.media.AudioAttributes;
import android.media.AudioFocusRequest;
import android.media.AudioManager;
import android.media.MediaPlayer;
import android.net.Uri;
import android.view.Surface;
import java.io.IOException;

final class Playback {
  interface Listener {
    void stateChanged();
    void failed();
    void audioUnavailable();
  }

  private static final AudioAttributes AUDIO = new AudioAttributes.Builder()
      .setUsage(AudioAttributes.USAGE_MEDIA)
      .setContentType(AudioAttributes.CONTENT_TYPE_MOVIE)
      .build();

  private final Context context;
  private final Listener listener;
  private final AudioManager audio;
  private final AudioFocusRequest focus;
  private MediaPlayer player;
  private Surface surface;
  private boolean ownsFocus;
  private boolean ready;
  private boolean playing;
  private boolean ended;
  private boolean muted;
  private boolean renderedFrame;
  private int duration;
  private int width;
  private int height;
  private int seekInFlight = -1;
  private int queuedSeek = -1;
  private boolean playAfterSeek;

  Playback(Context context, Listener listener) {
    this.context = context;
    this.listener = listener;
    audio = context.getSystemService(AudioManager.class);
    focus = new AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN)
        .setAudioAttributes(AUDIO)
        .setWillPauseWhenDucked(true)
        .setOnAudioFocusChangeListener(change -> {
          if (change < 0) {
            pause();
          }
        })
        .build();
  }

  void open(Uri uri, int resumeAt) {
    closeSource();
    MediaPlayer current = new MediaPlayer();
    player = current;
    current.setAudioAttributes(AUDIO);
    current.setVolume(muted ? 0f : 1f, muted ? 0f : 1f);
    current.setSurface(surface);
    current.setOnPreparedListener(candidate -> {
      if (candidate != player) {
        return;
      }
      ready = true;
      duration = Math.max(0, current.getDuration());
      width = current.getVideoWidth();
      height = current.getVideoHeight();
      if (resumeAt > 0) {
        seek(resumeAt);
      }
      listener.stateChanged();
    });
    current.setOnVideoSizeChangedListener((candidate, w, h) -> {
      if (candidate == player) {
        width = w;
        height = h;
        listener.stateChanged();
      }
    });
    current.setOnInfoListener((candidate, code, extra) -> {
      if (candidate == player && code == MediaPlayer.MEDIA_INFO_VIDEO_RENDERING_START) {
        renderedFrame = true;
        listener.stateChanged();
      }
      return false;
    });
    current.setOnCompletionListener(candidate -> {
      if (candidate == player) {
        ended = true;
        playing = false;
        playAfterSeek = false;
        releaseFocus();
        listener.stateChanged();
      }
    });
    current.setOnSeekCompleteListener(candidate -> {
      if (candidate != player) {
        return;
      }
      seekInFlight = -1;
      if (queuedSeek >= 0) {
        sendSeek();
      } else if (playAfterSeek) {
        playAfterSeek = false;
        play();
      }
      listener.stateChanged();
    });
    current.setOnErrorListener((candidate, what, extra) -> {
      if (candidate == player) {
        fail();
      }
      return true;
    });
    try {
      current.setDataSource(context, uri);
      current.prepareAsync();
    } catch (IOException | RuntimeException error) {
      fail();
    }
  }

  void setSurface(Surface next) {
    surface = next;
    if (player != null) {
      player.setSurface(next);
    }
  }

  boolean ready() { return ready; }
  boolean playing() { return playing; }
  boolean ended() { return ended; }
  boolean muted() { return muted; }
  boolean renderedFrame() { return renderedFrame; }
  int duration() { return duration; }
  int width() { return width; }
  int height() { return height; }

  int position() {
    if (!ready) {
      return 0;
    }
    if (queuedSeek >= 0) {
      return queuedSeek;
    }
    if (seekInFlight >= 0) {
      return seekInFlight;
    }
    return ended ? duration : player.getCurrentPosition();
  }

  void play() {
    if (!ready || playing) {
      return;
    }
    if (ended) {
      playAfterSeek = true;
      seek(0);
      return;
    }
    if (!muted && !ownsFocus) {
      ownsFocus = audio.requestAudioFocus(focus) == AudioManager.AUDIOFOCUS_REQUEST_GRANTED;
      if (!ownsFocus) {
        listener.audioUnavailable();
        return;
      }
    }
    player.start();
    playing = true;
    listener.stateChanged();
  }

  void pause() {
    playAfterSeek = false;
    if (ready && playing) {
      player.pause();
      playing = false;
      releaseFocus();
      listener.stateChanged();
    } else {
      releaseFocus();
    }
  }

  void seek(int positionMs) {
    if (!ready || duration <= 0) {
      return;
    }
    queuedSeek = Math.max(0, Math.min(duration - 1, positionMs));
    ended = false;
    if (seekInFlight < 0) {
      sendSeek();
    }
    listener.stateChanged();
  }

  private void sendSeek() {
    seekInFlight = queuedSeek;
    queuedSeek = -1;
    player.seekTo(seekInFlight, MediaPlayer.SEEK_CLOSEST);
  }

  void toggleMute() {
    if (!ready) {
      return;
    }
    if (muted && playing && !ownsFocus) {
      ownsFocus = audio.requestAudioFocus(focus) == AudioManager.AUDIOFOCUS_REQUEST_GRANTED;
      if (!ownsFocus) {
        listener.audioUnavailable();
        return;
      }
    }
    muted = !muted;
    player.setVolume(muted ? 0f : 1f, muted ? 0f : 1f);
    if (muted) {
      releaseFocus();
    }
    listener.stateChanged();
  }

  void closeSource() {
    MediaPlayer old = player;
    player = null;
    ready = playing = ended = renderedFrame = playAfterSeek = false;
    duration = width = height = 0;
    seekInFlight = queuedSeek = -1;
    releaseFocus();
    if (old != null) {
      old.release();
    }
  }

  private void fail() {
    closeSource();
    listener.failed();
  }

  private void releaseFocus() {
    if (ownsFocus) {
      ownsFocus = false;
      audio.abandonAudioFocusRequest(focus);
    }
  }
}
