package dev.vectie.mooncast;

import static android.view.ViewGroup.LayoutParams.MATCH_PARENT;
import static android.view.ViewGroup.LayoutParams.WRAP_CONTENT;

import android.content.Context;
import android.content.res.ColorStateList;
import android.graphics.Typeface;
import android.graphics.drawable.ColorDrawable;
import android.graphics.drawable.GradientDrawable;
import android.graphics.drawable.RippleDrawable;
import android.text.TextUtils;
import android.view.Gravity;
import android.widget.Button;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.SeekBar;
import android.widget.TextView;

final class PlayerScreen extends LinearLayout {
  private static final int BACKGROUND = 0xff080b14, PANEL = 0xff101626;
  private static final int BORDER = 0xff27314c, WHITE = 0xffeef2ff, MUTED = 0xffa7b1ca;
  private static final int MINT = 0xff73e7c5, RED = 0xffff7d8c;

  final VideoPreview preview;
  final TimelineView timeline;
  final SeekBar seek;
  final Button open;
  final Button sample;
  final Button play;
  final Button back;
  final Button forward;
  final Button mute;
  final TextView title;
  final TextView description;
  final TextView elapsed;
  final TextView duration;
  final TextView notice;

  private final LinearLayout body;
  private final LinearLayout controls;
  private final LinearLayout overlay;
  private final FrameLayout wave;
  private final TextView previewStatus;
  private final float density;

  PlayerScreen(Context context, VideoPreview.Listener videoListener) {
    super(context);
    density = getResources().getDisplayMetrics().density;
    setOrientation(VERTICAL);
    setBackgroundColor(BACKGROUND);

    var header = column(HORIZONTAL);
    header.setGravity(Gravity.CENTER_VERTICAL);
    header.setPadding(dp(20), dp(6), dp(16), dp(6));
    var wordmark = text(19, WHITE, true);
    wordmark.setText(R.string.app_name);
    header.addView(wordmark, new LayoutParams(0, WRAP_CONTENT, 1));
    open = button(R.string.open_file, false);
    header.addView(open, new LayoutParams(WRAP_CONTENT, dp(48)));
    addView(header, new LayoutParams(MATCH_PARENT, WRAP_CONTENT));

    body = column(VERTICAL);
    body.setPadding(dp(16), dp(8), dp(16), dp(16));
    addView(body, new LayoutParams(MATCH_PARENT, 0, 1));

    preview = new VideoPreview(context, videoListener);
    preview.setBackground(rounded(0xff070a13, BORDER, 12));
    preview.setClipToOutline(true);
    overlay = column(VERTICAL);
    overlay.setBackgroundColor(0xff070a13);
    overlay.setGravity(Gravity.CENTER);
    overlay.setPadding(dp(16), dp(12), dp(16), dp(12));
    previewStatus = text(16, MUTED, true);
    previewStatus.setGravity(Gravity.CENTER);
    previewStatus.setAccessibilityLiveRegion(ACCESSIBILITY_LIVE_REGION_POLITE);
    overlay.addView(previewStatus, new LayoutParams(MATCH_PARENT, WRAP_CONTENT));
    sample = button(R.string.play_sample, true);
    LayoutParams sampleBounds = new LayoutParams(WRAP_CONTENT, dp(48));
    sampleBounds.topMargin = dp(12);
    overlay.addView(sample, sampleBounds);
    preview.addView(overlay, new FrameLayout.LayoutParams(MATCH_PARENT, MATCH_PARENT));
    body.addView(preview);

    controls = column(VERTICAL);
    controls.setPadding(dp(14), dp(12), dp(14), dp(12));
    controls.setBackground(rounded(PANEL, BORDER, 12));
    body.addView(controls);

    title = text(19, WHITE, true);
    title.setSingleLine();
    title.setEllipsize(TextUtils.TruncateAt.END);
    controls.addView(title, new LayoutParams(MATCH_PARENT, WRAP_CONTENT));
    description = text(13, MUTED, false);
    controls.addView(description, new LayoutParams(MATCH_PARENT, WRAP_CONTENT));

    wave = new FrameLayout(context);
    LayoutParams waveBounds = new LayoutParams(MATCH_PARENT, dp(56));
    waveBounds.topMargin = dp(10);
    controls.addView(wave, waveBounds);
    timeline = new TimelineView(context);
    wave.addView(timeline, new FrameLayout.LayoutParams(MATCH_PARENT, MATCH_PARENT));
    seek = new SeekBar(context);
    seek.setProgressDrawable(new ColorDrawable(0));
    seek.setThumb(new ColorDrawable(0));
    seek.setBackgroundColor(0);
    seek.setPadding(0, 0, 0, 0);
    seek.setContentDescription(getResources().getString(R.string.seek_description));
    wave.addView(seek, new FrameLayout.LayoutParams(MATCH_PARENT, MATCH_PARENT));

    var times = column(HORIZONTAL);
    elapsed = text(13, MINT, false);
    duration = text(13, MUTED, false);
    times.addView(elapsed, new LayoutParams(0, WRAP_CONTENT, 1));
    times.addView(duration, new LayoutParams(WRAP_CONTENT, WRAP_CONTENT));
    controls.addView(times, new LayoutParams(MATCH_PARENT, WRAP_CONTENT));

    var transport = column(HORIZONTAL);
    back = button(R.string.rewind, false);
    back.setContentDescription(getResources().getString(R.string.back_description));
    play = button(R.string.play, true);
    forward = button(R.string.forward, false);
    forward.setContentDescription(getResources().getString(R.string.forward_description));
    mute = button(R.string.mute, false);
    addControl(transport, back, 55, 0);
    addControl(transport, play, 0, 1);
    addControl(transport, forward, 55, 0);
    addControl(transport, mute, 0, 1.05f);
    controls.addView(transport, new LayoutParams(MATCH_PARENT, WRAP_CONTENT));
    notice = text(13, RED, false);
    notice.setAccessibilityLiveRegion(ACCESSIBILITY_LIVE_REGION_POLITE);
    notice.setVisibility(GONE);
    controls.addView(notice);
    layoutFor(false);
  }

  void layoutFor(boolean wide) {
    body.setOrientation(wide ? HORIZONTAL : VERTICAL);
    preview.setLayoutParams(wide ? new LayoutParams(0, MATCH_PARENT, 1.45f)
        : new LayoutParams(MATCH_PARENT, 0, 1));
    LayoutParams panel = wide ? new LayoutParams(0, WRAP_CONTENT, 1)
        : new LayoutParams(MATCH_PARENT, WRAP_CONTENT);
    panel.gravity = Gravity.CENTER_VERTICAL;
    panel.leftMargin = wide ? dp(12) : 0;
    panel.topMargin = wide ? 0 : dp(12);
    controls.setLayoutParams(panel);
  }

  void show(boolean hasSource, boolean failed, boolean ready, boolean videoReady,
      boolean hasVideo, boolean hasDuration) {
    boolean audioOnly = hasSource && !failed && ready && !hasVideo;
    controls.setVisibility(hasSource && !failed ? VISIBLE : GONE);
    body.setGravity(audioOnly ? Gravity.CENTER : Gravity.NO_GRAVITY);
    preview.setVisibility(audioOnly ? GONE : VISIBLE);
    LayoutParams waveBounds = (LayoutParams) wave.getLayoutParams();
    int waveHeight = dp(audioOnly ? 104 : 56);
    if (waveBounds.height != waveHeight) {
      waveBounds.height = waveHeight;
      wave.setLayoutParams(waveBounds);
    }
    overlay.setVisibility(videoReady ? GONE : VISIBLE);
    sample.setVisibility(!hasSource || failed ? VISIBLE : GONE);
    previewStatus.setText(failed ? R.string.failed : !hasSource ? R.string.empty_title
        : !ready ? R.string.loading : hasVideo ? R.string.ready_video : R.string.audio_only);
    play.setEnabled(ready);
    mute.setEnabled(ready);
    seek.setEnabled(ready && hasDuration);
    back.setEnabled(ready && hasDuration);
    forward.setEnabled(ready && hasDuration);
  }

  private void addControl(LinearLayout row, Button button, int width, float weight) {
    LayoutParams params = new LayoutParams(dp(width), dp(48), weight);
    params.topMargin = dp(12);
    params.leftMargin = row.getChildCount() == 0 ? 0 : dp(6);
    row.addView(button, params);
  }

  private LinearLayout column(int orientation) {
    var layout = new LinearLayout(getContext());
    layout.setOrientation(orientation);
    return layout;
  }

  private TextView text(int size, int color, boolean strong) {
    var label = new TextView(getContext());
    label.setTextSize(size);
    label.setTextColor(color);
    if (strong) {
      label.setTypeface(Typeface.create("sans-serif-medium", Typeface.NORMAL));
    }
    return label;
  }

  private Button button(int text, boolean primary) {
    var button = new Button(getContext());
    button.setText(text);
    button.setTextSize(14);
    button.setAllCaps(false);
    button.setMinWidth(0);
    button.setMinimumWidth(0);
    button.setMinHeight(0);
    button.setMinimumHeight(0);
    button.setPadding(dp(5), 0, dp(5), 0);
    button.setTextColor(primary ? BACKGROUND : WHITE);
    int fill = primary ? MINT : 0xff161e31;
    button.setBackground(new RippleDrawable(ColorStateList.valueOf(0x33557b9f),
        rounded(fill, primary ? MINT : BORDER, 8), null));
    return button;
  }

  private GradientDrawable rounded(int color, int stroke, int radius) {
    var shape = new GradientDrawable();
    shape.setCornerRadius(dp(radius));
    shape.setColor(color);
    shape.setStroke(dp(1), stroke);
    return shape;
  }

  private int dp(int value) {
    return Math.round(density * value);
  }
}
