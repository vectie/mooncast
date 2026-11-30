package dev.vectie.mooncast.nativestudio;

import android.content.res.AssetManager;
import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.Color;
import android.view.MotionEvent;
import android.view.View;
import android.view.ViewConfiguration;
import java.nio.charset.StandardCharsets;
import org.json.JSONObject;

final class StudioView extends View {
  static { System.loadLibrary("mooncast_native_studio"); }

  private final StudioActivity activity;
  private final float scale;
  private final int slop;
  private long handle;
  private Bitmap frame;
  private boolean dirty = true;
  private boolean scheduled;
  private boolean dragging;
  private float initialY;
  private float lastY;

  StudioView(StudioActivity activity) {
    super(activity);
    this.activity = activity;
    scale = getResources().getDisplayMetrics().density;
    slop = ViewConfiguration.get(activity).getScaledTouchSlop();
    setFocusable(true);
    setContentDescription("Mooncast workspace");
    handle = open(activity.getAssets(), this);
  }

  void send(JSONObject value) {
    if (handle != 0) message(handle, value.toString().getBytes(StandardCharsets.UTF_8));
  }

  @SuppressWarnings("unused") // Called from Loppia's frame callback.
  private void requestFrame() {
    dirty = true;
    postInvalidateOnAnimation();
    if (!scheduled) {
      scheduled = true;
      post(() -> {
        scheduled = false;
        byte[] effect;
        while (handle != 0 && (effect = next(handle)) != null) {
          activity.handleEffect(new String(effect, StandardCharsets.UTF_8));
        }
      });
    }
  }

  @Override
  protected void onSizeChanged(int width, int height, int oldWidth, int oldHeight) {
    super.onSizeChanged(width, height, oldWidth, oldHeight);
    frame = null;
    dirty = true;
  }

  @Override
  protected void onDraw(Canvas canvas) {
    if (handle == 0 || getWidth() <= 0 || getHeight() <= 0) {
      canvas.drawColor(Color.rgb(8, 10, 14));
      return;
    }
    if (frame == null) frame = Bitmap.createBitmap(getWidth(), getHeight(), Bitmap.Config.ARGB_8888);
    if (dirty) {
      dirty = false;
      if (!paint(handle, frame, scale)) return;
    }
    canvas.drawBitmap(frame, 0, 0, null);
  }

  @Override
  public boolean onTouchEvent(MotionEvent event) {
    if (handle == 0) return false;
    float y = event.getY();
    switch (event.getActionMasked()) {
      case MotionEvent.ACTION_DOWN:
        initialY = lastY = y;
        dragging = false;
        return true;
      case MotionEvent.ACTION_MOVE:
        if (dragging || Math.abs(y - initialY) > slop) {
          dragging = true;
          scroll(handle, 0, (lastY - y) / scale);
          lastY = y;
        }
        return true;
      case MotionEvent.ACTION_UP:
        if (!dragging && tap(handle, event.getX() / scale, y / scale)) performClick();
        return true;
      case MotionEvent.ACTION_CANCEL:
        dragging = false;
        return true;
      default:
        return super.onTouchEvent(event);
    }
  }

  @Override public boolean performClick() {
    super.performClick();
    return true;
  }

  void release() {
    if (handle != 0) {
      close(handle);
      handle = 0;
    }
    frame = null;
  }

  private static native long open(AssetManager assets, StudioView view);
  private static native void close(long handle);
  private static native void message(long handle, byte[] json);
  private static native byte[] next(long handle);
  private static native boolean paint(long handle, Bitmap target, float scale);
  private static native boolean tap(long handle, float x, float y);
  private static native void scroll(long handle, float dx, float dy);
}
