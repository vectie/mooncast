package dev.vectie.mooncast.nativestudio;

import android.app.Activity;
import android.app.AlertDialog;
import android.app.Dialog;
import android.graphics.Color;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.text.InputType;
import android.view.Gravity;
import android.view.WindowInsets;
import android.view.WindowManager;
import android.widget.Button;
import android.widget.EditText;
import android.widget.FrameLayout;
import android.widget.MediaController;
import android.widget.Toast;
import android.widget.VideoView;
import android.window.OnBackInvokedDispatcher;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.net.HttpURLConnection;
import java.net.URI;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import org.json.JSONException;
import org.json.JSONObject;
import org.json.JSONTokener;

public final class StudioActivity extends Activity {
  private static final String SETTINGS = "mooncast_native";
  private static final String SERVER = "server_origin";
  private final ExecutorService transport = Executors.newFixedThreadPool(3);
  private final String client = UUID.randomUUID().toString();
  private StudioView studio;
  private ServerOrigin origin;

  @Override
  protected void onCreate(Bundle state) {
    super.onCreate(state);
    studio = new StudioView(this);
    var root = new FrameLayout(this);
    root.addView(studio, new FrameLayout.LayoutParams(-1, -1));
    if (Build.VERSION.SDK_INT >= 30) {
      getWindow().setDecorFitsSystemWindows(false);
      root.setOnApplyWindowInsetsListener((view, insets) -> {
        var safe = insets.getInsets(WindowInsets.Type.systemBars()
            | WindowInsets.Type.displayCutout() | WindowInsets.Type.ime());
        root.setPadding(safe.left, safe.top, safe.right, safe.bottom);
        return insets;
      });
    } else {
      root.setFitsSystemWindows(true);
    }
    setContentView(root);
    if (Build.VERSION.SDK_INT >= 33) {
      getOnBackInvokedDispatcher().registerOnBackInvokedCallback(
          OnBackInvokedDispatcher.PRIORITY_DEFAULT, this::back);
    }
    ServerOrigin saved = ServerOrigin.parse(getSharedPreferences(SETTINGS, MODE_PRIVATE).getString(SERVER, ""));
    if (saved != null) connect(saved);
  }

  @Override public void onBackPressed() { back(); }

  private void back() { studio.send(new JSONObject(Map.of("event", "back"))); }

  @Override
  protected void onDestroy() {
    transport.shutdownNow();
    studio.release();
    super.onDestroy();
  }

  private void connect(ServerOrigin server) {
    origin = server;
    getSharedPreferences(SETTINGS, MODE_PRIVATE).edit().putString(SERVER, server.toString()).apply();
    studio.send(new JSONObject(Map.of("event", "connect", "client", client)));
  }

  void handleEffect(String value) {
    try {
      var effect = new JSONObject(value);
      switch (effect.getString("effect")) {
        case "edit" -> edit(effect.getString("field"), effect.getString("label"), effect.getString("value"));
        case "http" -> execute(effect);
        case "media" -> play(effect.getString("path"));
        default -> throw new JSONException("Unknown workspace effect");
      }
    } catch (JSONException error) {
      toast("Mooncast could not open this action.");
    }
  }

  private void edit(String field, String label, String value) {
    EditText input = new EditText(this);
    boolean multiline = switch (field) {
      case "annotation", "objective", "artifact-content", "artifact-note", "decision-note" -> true;
      default -> false;
    };
    input.setSingleLine(!multiline);
    if (multiline) input.setMaxLines(9);
    input.setInputType(field.equals("server") ? InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_VARIATION_URI
        : InputType.TYPE_CLASS_TEXT | (multiline ? InputType.TYPE_TEXT_FLAG_MULTI_LINE : 0)
            | (field.equals("artifact-content") ? InputType.TYPE_TEXT_FLAG_NO_SUGGESTIONS : 0));
    input.setText(field.equals("server") && origin != null ? origin.toString() : value);
    var container = new FrameLayout(this);
    int padding = Math.round(20 * getResources().getDisplayMetrics().density);
    container.setPadding(padding, 0, padding, 0);
    container.addView(input, new FrameLayout.LayoutParams(-1, -2));
    var dialog = new AlertDialog.Builder(this).setTitle(label).setView(container)
        .setNegativeButton("Cancel", null)
        .setPositiveButton(field.equals("server") ? "Connect" : "Done", null).create();
    dialog.setOnShowListener(ignored -> {
      input.requestFocus();
      input.setSelection(input.length());
      dialog.getButton(AlertDialog.BUTTON_POSITIVE).setOnClickListener(view -> {
        String entered = input.getText().toString();
        if (field.equals("server")) {
          ServerOrigin server = ServerOrigin.parse(entered);
          if (server == null) {
            input.setError("Enter an HTTPS server address.");
            return;
          }
          dialog.dismiss();
          connect(server);
        } else {
          dialog.dismiss();
          studio.send(new JSONObject(Map.of("event", "edit", "field", field, "value", entered)));
        }
      });
    });
    if (dialog.getWindow() != null) {
      dialog.getWindow().setSoftInputMode(WindowManager.LayoutParams.SOFT_INPUT_STATE_ALWAYS_VISIBLE);
    }
    dialog.show();
  }

  private static URI address(ServerOrigin server, String path) {
    if (server == null || !path.startsWith("/api/")) throw new IllegalArgumentException("Invalid Mooncast path");
    URI target = URI.create(server.toString() + path);
    if (!server.matches(Uri.parse(target.toString()))) throw new IllegalArgumentException("Invalid Mooncast origin");
    return target;
  }

  private void execute(JSONObject effect) throws JSONException {
    var server = origin;
    int id = effect.getInt("id");
    int timeout = effect.optInt("timeout_seconds", 24);
    String verb = effect.getString("method");
    String path = effect.getString("path");
    Object body = effect.get("body");
    transport.execute(() -> {
      var result = new JSONObject(Map.of("event", "reply", "id", id, "status", 0, "body", JSONObject.NULL));
      HttpURLConnection connection = null;
      try {
        if (!verb.equals("GET") && !verb.equals("POST")) throw new IOException("Unsupported workspace action");
        URL url = address(server, path).toURL();
        connection = (HttpURLConnection) url.openConnection();
        connection.setInstanceFollowRedirects(false);
        connection.setConnectTimeout(12000);
        connection.setReadTimeout(timeout * 1000);
        connection.setRequestMethod(verb);
        connection.setRequestProperty("Accept", "application/json");
        if (verb.equals("POST")) {
          connection.setDoOutput(true);
          connection.setRequestProperty("Content-Type", "application/json");
          try (var output = connection.getOutputStream()) {
            output.write(body.toString().getBytes(StandardCharsets.UTF_8));
          }
        }
        int status = connection.getResponseCode();
        result.put("status", status);
        try (var input = status >= 400 ? connection.getErrorStream() : connection.getInputStream()) {
          if (input != null) {
            var buffer = new byte[16384];
            var received = new ByteArrayOutputStream();
            for (int count; (count = input.read(buffer)) >= 0;) {
              if (received.size() + count > 24 * 1024 * 1024) throw new IOException("Mooncast response too large");
              received.write(buffer, 0, count);
            }
            if (received.size() > 0) {
              result.put("body", new JSONTokener(received.toString("UTF-8")).nextValue());
            }
          }
        }
      } catch (IOException | JSONException | IllegalArgumentException ignored) {
        result = new JSONObject(Map.of("event", "reply", "id", id, "status", 0, "body", JSONObject.NULL));
      } finally {
        if (connection != null) connection.disconnect();
      }
      JSONObject response = result;
      runOnUiThread(() -> studio.send(response));
    });
  }

  private void play(String path) {
    try {
      Uri url = Uri.parse(address(origin, path).toString());
      var player = new VideoView(this);
      Dialog dialog = new Dialog(this);
      FrameLayout container = new FrameLayout(this);
      container.setBackgroundColor(Color.BLACK);
      container.addView(player, new FrameLayout.LayoutParams(-1, -1, Gravity.CENTER));
      Button close = new Button(this);
      close.setText("Close");
      close.setOnClickListener(ignored -> dialog.dismiss());
      container.addView(close, new FrameLayout.LayoutParams(-2, -2, Gravity.TOP | Gravity.END));
      dialog.setContentView(container);
      var controls = new MediaController(this);
      player.setMediaController(controls);
      player.setVideoURI(url);
      player.setOnErrorListener((media, what, extra) -> {
        dialog.dismiss();
        toast("Could not play the episode master.");
        return true;
      });
      dialog.setOnDismissListener(ignored -> player.stopPlayback());
      dialog.show();
      if (dialog.getWindow() != null) dialog.getWindow().setLayout(-1, -1);
      player.start();
    } catch (IllegalArgumentException error) {
      toast("Could not play the episode master.");
    }
  }

  private void toast(String text) { Toast.makeText(this, text, Toast.LENGTH_SHORT).show(); }
}
