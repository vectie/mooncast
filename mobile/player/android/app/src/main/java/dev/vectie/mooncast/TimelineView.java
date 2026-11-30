package dev.vectie.mooncast;

import android.content.Context;
import android.content.res.AssetManager;
import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.graphics.Rect;
import android.view.View;

final class TimelineView extends View {
  static {
    System.loadLibrary("mooncast_player");
  }

  private final Bitmap frame = Bitmap.createBitmap(360, 64, Bitmap.Config.ARGB_8888);
  private final Paint paint = new Paint(Paint.FILTER_BITMAP_FLAG);
  private final Rect bounds = new Rect();
  private long handle;
  private int lastColumn = -1;
  private boolean dirty = true;

  TimelineView(Context context) {
    super(context);
    handle = open(context.getAssets(), this);
    setImportantForAccessibility(IMPORTANT_FOR_ACCESSIBILITY_NO);
    if (handle == 0) {
      throw new IllegalStateException("Could not initialize the Mooncast timeline.");
    }
  }

  void showPeaks(byte[] values) {
    dirty = true;
    peaks(handle, values);
  }

  void showProgress(int position, int duration) {
    double progress = duration > 0 ? Math.min(1.0, Math.max(0.0, (double) position / duration)) : 0;
    int column = (int) (progress * frame.getWidth());
    if (column != lastColumn) {
      lastColumn = column;
      dirty = true;
      seek(handle, progress);
    }
  }

  void release() {
    close(handle);
    handle = 0;
  }

  @Override
  protected void onSizeChanged(int width, int height, int oldWidth, int oldHeight) {
    bounds.set(0, 0, width, height);
  }

  @Override
  protected void onDraw(Canvas canvas) {
    if (dirty && handle != 0) {
      dirty = !paint(handle, frame);
    }
    if (!dirty) {
      canvas.drawBitmap(frame, null, bounds, paint);
    }
  }

  private static native long open(AssetManager assets, TimelineView view);
  private static native void close(long handle);
  private static native void peaks(long handle, byte[] peaks);
  private static native void seek(long handle, double progress);
  private static native boolean paint(long handle, Bitmap frame);
}
