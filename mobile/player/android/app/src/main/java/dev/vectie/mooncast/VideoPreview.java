package dev.vectie.mooncast;

import android.content.Context;
import android.os.Build;
import android.view.Gravity;
import android.view.Surface;
import android.view.SurfaceHolder;
import android.view.SurfaceView;
import android.widget.FrameLayout;

final class VideoPreview extends FrameLayout implements SurfaceHolder.Callback {
  interface Listener {
    void surfaceChanged(Surface surface);
  }

  private final Listener listener;
  private final SurfaceView video;
  private int videoWidth;
  private int videoHeight;

  VideoPreview(Context context, Listener listener) {
    super(context);
    this.listener = listener;
    video = new SurfaceView(context);
    video.setImportantForAccessibility(IMPORTANT_FOR_ACCESSIBILITY_NO);
    if (Build.VERSION.SDK_INT >= 34) {
      video.setSurfaceLifecycle(SurfaceView.SURFACE_LIFECYCLE_FOLLOWS_ATTACHMENT);
    }
    video.getHolder().addCallback(this);
    addView(video, new FrameLayout.LayoutParams(1, 1, Gravity.CENTER));
  }

  void setVideoSize(int width, int height) {
    if (width != videoWidth || height != videoHeight) {
      videoWidth = width;
      videoHeight = height;
      fitVideo();
    }
  }

  @Override
  protected void onSizeChanged(int width, int height, int beforeWidth, int beforeHeight) {
    super.onSizeChanged(width, height, beforeWidth, beforeHeight);
    fitVideo();
  }

  private void fitVideo() {
    float scale = videoWidth > 0 && videoHeight > 0
        ? Math.min(getWidth() / (float) videoWidth, getHeight() / (float) videoHeight) : 0;
    int w = Math.max(1, Math.round(scale * videoWidth));
    int h = Math.max(1, Math.round(scale * videoHeight));
    FrameLayout.LayoutParams bounds = (FrameLayout.LayoutParams) video.getLayoutParams();
    if (bounds.width != w || bounds.height != h) {
      bounds.width = w;
      bounds.height = h;
      video.setLayoutParams(bounds);
    }
  }

  @Override
  public void surfaceCreated(SurfaceHolder holder) {
    listener.surfaceChanged(holder.getSurface());
  }

  @Override
  public void surfaceChanged(SurfaceHolder holder, int format, int width, int height) {}

  @Override
  public void surfaceDestroyed(SurfaceHolder holder) {
    listener.surfaceChanged(null);
  }
}
