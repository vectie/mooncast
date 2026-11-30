package dev.vectie.mooncast.studio;

import android.app.Activity;
import android.app.Instrumentation;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import android.os.SystemClock;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicReference;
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
      await("Studio creation form", "!!document.querySelector('.create-project input')");
      field(".create-project", "Project id", id);
      field(".create-project", "Title", "Android test episode");
      field(".create-project", "Payable objective", "Produce a synthetic test episode.");
      field(".create-project", "Audience", "Mooncast test operators");
      field(".create-project", "Channels", "review-only");
      field(".create-project", "Rights owner", "Synthetic fixture owner");
      button("Rights remain pending");
      button("Create governed project");
      await("loaded Studio project", "document.querySelector('.workspace-context').textContent.includes('Android test episode')");

      evaluate("document.querySelector('[aria-label=\"Open Mooncast cut editor\"]').click()");
      await("Cut Editor", "!!document.querySelector('.mooncast-editor')");
      if (evaluate("!!document.querySelector('.editor-first-use button')").equals("true")) {
        button("Create creative workspace");
      } else {
        evaluate("[...document.querySelectorAll('.project-controls button')]"
            + ".find(button => /^(Open selected|Reload) project$/.test(button.textContent.trim()))?.click()");
      }
      await("timeline", "!!document.querySelector('.timeline-scroll')");
      assertFits("Timeline");
      button("Graph");
      await("Graph", "!!document.querySelector('.workspace-canvas')");
      assertFits("Graph");
      button("Review");
      await("Editor Review", "!!document.querySelector('.workspace-review')");
      assertFits("Editor Review");
      button("Player");
      await("Player", "!!document.querySelector('.standalone-player input[type=file]')");
      assertFits("Player");
      evaluate("document.querySelector('.project-controls a').click()");
      await("return to Studio", "!!document.querySelector('.studio-shell')");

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
    check(evaluate("document.documentElement.scrollWidth <= innerWidth + 1").equals("true"),
        surface + " overflows the phone viewport.");
    AtomicReference<Boolean> visible = new AtomicReference<>();
    runOnMainSync(() -> visible.set(app.surfaceVisible() && app.browser().isShown()));
    check(visible.get(), surface + " is hidden by the native shell.");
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
