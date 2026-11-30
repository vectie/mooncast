package dev.vectie.mooncast.studio;

import android.accessibilityservice.AccessibilityService;
import android.app.Activity;
import android.app.Instrumentation;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import android.os.SystemClock;
import android.view.InputDevice;
import android.view.MotionEvent;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicReference;
import org.json.JSONArray;
import org.json.JSONObject;

public final class WorkspaceTest extends Instrumentation {
  private Bundle args;
  private WorkspaceActivity app;

  @Override
  public void onCreate(Bundle args) {
    super.onCreate(args);
    this.args = args;
    start();
  }

  @Override
  public void onStart() {
    Bundle result = new Bundle();
    try {
      ServerOrigin server = ServerOrigin.parse(args.getString("origin", "http://127.0.0.1:4327"));
      check(server != null, "Test server address is invalid.");
      var launch = new Intent(Intent.ACTION_MAIN)
          .setClassName(getTargetContext(), WorkspaceActivity.class.getName())
          .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TASK);
      app = (WorkspaceActivity) startActivitySync(launch);
      long started = SystemClock.uptimeMillis();
      runOnMainSync(() -> app.connect(server));
      await("Studio", "!!document.querySelector('.studio-shell')");
      long studioReady = SystemClock.uptimeMillis() - started;
      assertFits("Studio");

      String id = "android-fixture-" + System.currentTimeMillis();
      String title = "Android test episode " + id;
      evaluate("document.querySelector('[aria-label=' + JSON.stringify('Create a governed project') + ']').click()");
      await("Studio creation form", "!!document.querySelector('.create-project input')");
      field(".create-project", "Project id", id);
      field(".create-project", "Title", title);
      field(".create-project", "Payable objective", "Produce a synthetic test episode.");
      field(".create-project", "Audience", "Mooncast test operators");
      field(".create-project", "Channels", "review-only");
      field(".create-project", "Rights owner", "Synthetic fixture owner");
      button("Rights remain pending");
      button("Create governed project");
      await("loaded Studio project", "document.querySelector('.workspace-context').textContent.includes("
          + JSONObject.quote(title) + ")");
      button("Overview");
      await("populated Studio overview", "!!document.querySelector('.gate-rail')");
      assertFits("Populated Studio overview");

      tap("[aria-label=\"Open Mooncast cut editor\"]");
      await("Cut Editor", "!!document.querySelector('.mooncast-editor')");
      String openEditor = "[...document.querySelectorAll('.project-controls button,.editor-first-use button')]"
          + ".find(button => !button.disabled && /^(?:(?:Open selected|Reload) project|Create creative workspace)$/"
          + ".test(button.textContent.trim()))";
      await("Editor project action", "!!(" + openEditor + ")");
      boolean projectFree = evaluate("!!document.querySelector('.editor-first-use')").equals("true");
      evaluate(openEditor + ".click()");
      if (!projectFree) {
        await("timeline", "!!document.querySelector('.timeline-scroll')");
        assertFits("Timeline");
        button("Graph");
      }
      await("Graph", "!!document.querySelector('.workspace-canvas')");
      assertFits("Graph");
      button("Review");
      await("Editor Review", "!!document.querySelector('.workspace-review')");
      assertFits("Editor Review");
      button("Player");
      await("Player", "!!document.querySelector('.standalone-player input[type=file]')");
      assertFits("Player");
      tap(".project-controls a");
      await("return to Studio", "!!document.querySelector('.studio-shell')");
      check(getUiAutomation().performGlobalAction(AccessibilityService.GLOBAL_ACTION_BACK),
          "Android Back could not be invoked.");
      await("Android Back to the Editor", "!!document.querySelector('.mooncast-editor')");

      String invite = args.getString("review");
      if (invite != null) {
        Uri url = Uri.parse(invite);
        ServerOrigin reviewServer = ServerOrigin.forReviewLink(url);
        check(reviewServer != null, "Test invite address is invalid.");
        runOnMainSync(() -> app.openReview(url, reviewServer));
        await("Client Review", "!!document.querySelector('.annotation-form')");
        assertFits("Client Review");
        await("review video metadata", "document.querySelector('video')?.duration > 0");
        String note = "Android test note " + id;
        field(".annotation-form", "Timecode in seconds", "5");
        field(".annotation-form", "Your name", "Android test reviewer");
        field(".annotation-form", "Annotation", note);
        button("Add annotation");
        await("persisted client annotation", "document.querySelector('.annotation-list').textContent.includes("
            + JSONObject.quote(note) + ")");
      }
      result.putString("stream", "\nMOONCAST WORKSPACE PASS. Studio ready in " + studioReady
          + " ms after Connect. Project creation, workspace links, editor lenses and phone widths passed."
          + (projectFree ? " Project-free Graph passed." : " Existing-project timeline passed.")
          + " Android Back passed."
          + (invite == null ? "" : " Client Review media and annotation persistence passed.") + "\n");
      finish(Activity.RESULT_OK, result);
    } catch (Exception | AssertionError error) {
      result.putString("stream", "\nMOONCAST WORKSPACE FAILED. " + error + "\n");
      finish(Activity.RESULT_CANCELED, result);
    }
  }

  private void field(String scope, String label, String value) throws InterruptedException {
    String selector = JSONObject.quote(scope + " label");
    String edit = """
        (() => {
          const field = [...document.querySelectorAll(%s)]
            .find(label => label.querySelector('span')?.textContent.trim() === %s);
          const input = field?.querySelector('input,textarea');
          if (!input) return false;
          input.value = %s;
          input.dispatchEvent(new Event('input', {bubbles: true}));
          return true;
        })()
        """.formatted(selector, JSONObject.quote(label), JSONObject.quote(value));
    check(evaluate(edit).equals("true"), "Missing field " + label);
  }

  private void button(String text) throws InterruptedException {
    String click = """
        (() => {
          const button = [...document.querySelectorAll('button')]
            .find(button => button.textContent.trim() === %s && !button.disabled);
          button?.click();
          return !!button;
        })()
        """.formatted(JSONObject.quote(text));
    check(evaluate(click).equals("true"), "Missing enabled button " + text);
  }

  private void assertFits(String surface) throws InterruptedException {
    check(evaluate("document.documentElement.scrollWidth <= document.documentElement.clientWidth + 1").equals("true"),
        surface + " overflows the phone viewport.");
    AtomicReference<Boolean> visible = new AtomicReference<>();
    runOnMainSync(() -> visible.set(app.surfaceVisible() && app.browser().isShown()));
    check(visible.get(), surface + " is hidden by the native shell.");
  }

  private void tap(String selector) throws Exception {
    var point = new JSONArray(evaluate("""
        (() => {
          const item = document.querySelector(%s);
          item.scrollIntoView({block: 'center', inline: 'center'});
          const rect = item.getBoundingClientRect();
          return [
            (rect.left + rect.width / 2) * devicePixelRatio,
            (rect.top + rect.height / 2) * devicePixelRatio
          ];
        })()
        """.formatted(JSONObject.quote(selector))));
    int[] position = new int[2];
    runOnMainSync(() -> app.browser().getLocationOnScreen(position));
    float x = position[0] + (float) point.getDouble(0);
    float y = position[1] + (float) point.getDouble(1);
    long started = SystemClock.uptimeMillis();
    for (int action : new int[]{MotionEvent.ACTION_DOWN, MotionEvent.ACTION_UP}) {
      MotionEvent event = MotionEvent.obtain(started, SystemClock.uptimeMillis(), action, x, y, 0);
      event.setSource(InputDevice.SOURCE_TOUCHSCREEN);
      try {
        check(getUiAutomation().injectInputEvent(event, true), "Could not tap " + selector);
      } finally {
        event.recycle();
      }
    }
  }

  private void await(String description, String condition) throws InterruptedException {
    long deadline = SystemClock.uptimeMillis() + 12_000;
    while (SystemClock.uptimeMillis() < deadline) {
      if (evaluate(condition).equals("true")) return;
      SystemClock.sleep(70);
    }
    throw new AssertionError("Timed out waiting for " + description);
  }

  private String evaluate(String script) throws InterruptedException {
    var result = new AtomicReference<String>();
    var complete = new CountDownLatch(1);
    runOnMainSync(() -> app.browser().evaluateJavascript(script, value -> {
      result.set(value);
      complete.countDown();
    }));
    check(complete.await(3, TimeUnit.SECONDS), "Web surface did not respond.");
    return result.get();
  }

  private static void check(boolean condition, String failure) {
    if (!condition) throw new AssertionError(failure);
  }
}
