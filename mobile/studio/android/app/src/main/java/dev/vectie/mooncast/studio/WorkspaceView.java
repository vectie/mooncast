package dev.vectie.mooncast.studio;

import android.content.Context;
import android.content.res.AssetManager;
import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.Rect;
import android.view.Gravity;
import android.view.View;
import android.webkit.WebView;
import android.widget.FrameLayout;

final class WorkspaceView extends FrameLayout {
  static {
    System.loadLibrary("mooncast_studio");
  }

  static final int BACKGROUND = 0xff080a0e;
  private final WebView web;
  private final float density;
  private final Rect backdropBounds = new Rect();
  private long session;
  private Bitmap backdrop;
  private boolean dirty = true;
  private boolean hosted;

  WorkspaceView(Context context, WebView web, View status) {
    super(context);
    this.web = web;
    density = getResources().getDisplayMetrics().density;
    setWillNotDraw(false);
    setBackgroundColor(BACKGROUND);
    web.setVisibility(View.INVISIBLE);
    addView(web, new LayoutParams(0, 0));
    addView(status, new LayoutParams(LayoutParams.MATCH_PARENT, LayoutParams.WRAP_CONTENT, Gravity.CENTER));
    session = open(context.getAssets(), this);
    if (session == 0) throw new IllegalStateException("Could not initialize Mooncast.");
  }

  void showWorkspace(boolean visible) {
    if (visible != hosted && session != 0) {
      hosted = visible;
      visible(session, visible);
      web.setVisibility(visible ? View.VISIBLE : View.INVISIBLE);
    }
  }

  @SuppressWarnings("unused") // Called by the Loppia frame target on the UI thread.
  private void requestFrame() {
    dirty = true;
    requestLayout();
    invalidate();
  }

  void release() {
    close(session);
    session = 0;
  }

  @Override
  protected void onMeasure(int widthSpec, int heightSpec) {
    int width = Math.max(0, MeasureSpec.getSize(widthSpec) - getPaddingLeft() - getPaddingRight());
    int height = Math.max(0, MeasureSpec.getSize(heightSpec) - getPaddingTop() - getPaddingBottom());
    float[] rectangle = bounds(session, width / density, height / density);
    LayoutParams placement = (LayoutParams) web.getLayoutParams();
    if (rectangle != null) {
      placement.leftMargin = Math.round(rectangle[0] * density);
      placement.topMargin = Math.round(rectangle[1] * density);
      placement.width = Math.min(width - placement.leftMargin, Math.round(rectangle[2] * density));
      placement.height = Math.min(height - placement.topMargin, Math.round(rectangle[3] * density));
    } else {
      // An attached WebView needs a viewport while it prepares its first frame.
      placement.leftMargin = 0;
      placement.topMargin = 0;
      placement.width = width;
      placement.height = height;
    }
    super.onMeasure(widthSpec, heightSpec);
  }

  @Override
  protected void onDraw(Canvas canvas) {
    if (hosted || session == 0) return;
    int width = Math.round(getWidth() / density);
    int height = Math.round(getHeight() / density);
    if (width <= 0 || height <= 0) return;
    if (backdrop == null || backdrop.getWidth() != width || backdrop.getHeight() != height) {
      backdrop = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888);
      dirty = true;
    }
    if (dirty) dirty = !paint(session, backdrop);
    if (!dirty) {
      backdropBounds.set(0, 0, getWidth(), getHeight());
      canvas.drawBitmap(backdrop, null, backdropBounds, null);
    }
  }

  private static native long open(AssetManager assets, WorkspaceView view);
  private static native void close(long session);
  private static native void visible(long session, boolean visible);
  private static native float[] bounds(long session, float width, float height);
  private static native boolean paint(long session, Bitmap bitmap);
}
