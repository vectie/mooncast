package dev.vectie.mooncast.studio;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.ActivityNotFoundException;
import android.content.Intent;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.text.InputType;
import android.view.Gravity;
import android.view.View;
import android.view.WindowInsets;
import android.webkit.CookieManager;
import android.webkit.RenderProcessGoneDetail;
import android.webkit.ValueCallback;
import android.webkit.WebChromeClient;
import android.webkit.WebResourceError;
import android.webkit.WebResourceRequest;
import android.webkit.WebResourceResponse;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.Button;
import android.widget.EditText;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.TextView;
import android.widget.Toast;
import android.window.OnBackInvokedDispatcher;
import java.io.IOException;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

public final class WorkspaceActivity extends Activity {
  private static final int OPEN_DOCUMENT = 1;
  private static final int SAVE_EXPORT = 2;
  private static final String PREFS = "mooncast_connection";
  private static final String SERVER = "server_origin";
  private final ExecutorService io = Executors.newSingleThreadExecutor();
  private FrameLayout root;
  private WorkspaceView workspace;
  private WebView browser;
  private LinearLayout status;
  private TextView message;
  private Button retry;
  private Button settings;
  private ServerOrigin origin;
  private String entryUrl;
  private boolean mainFrameFailed;
  private boolean surfaceVisible;
  private ValueCallback<Uri[]> fileReply;
  private Documents.Export pendingSave;
  private View fullscreen;
  private WebChromeClient.CustomViewCallback fullscreenReply;

  @Override
  protected void onCreate(Bundle state) {
    super.onCreate(state);
    root = new FrameLayout(this);
    status = new LinearLayout(this);
    status.setOrientation(LinearLayout.VERTICAL);
    status.setGravity(Gravity.CENTER);
    status.setPadding(dp(24), dp(12), dp(24), dp(12));
    message = new TextView(this);
    message.setGravity(Gravity.CENTER);
    message.setTextSize(17);
    message.setTextColor(0xfff4f6f8);
    message.setAccessibilityLiveRegion(View.ACCESSIBILITY_LIVE_REGION_POLITE);
    status.addView(message);
    settings = new Button(this);
    settings.setAllCaps(false);
    settings.setOnClickListener(view -> askServer());
    status.addView(settings);
    var review = new Button(this);
    review.setAllCaps(false);
    review.setText(R.string.open_review);
    review.setOnClickListener(view -> askAddress(true));
    status.addView(review);
    retry = new Button(this);
    retry.setAllCaps(false);
    retry.setText(R.string.retry);
    retry.setOnClickListener(view -> reload());
    status.addView(retry);
    buildBrowser();
    if (Build.VERSION.SDK_INT >= 30) {
      if (Build.VERSION.SDK_INT < 35) getWindow().setDecorFitsSystemWindows(false);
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
    ServerOrigin saved = ServerOrigin.parse(getSharedPreferences(PREFS, MODE_PRIVATE).getString(SERVER, ""));
    if (saved == null) {
      connectionStatus(R.string.server_prompt, false);
    } else {
      connect(saved);
    }
  }

  private void buildBrowser() {
    browser = new WebView(this);
    WebSettings preferences = browser.getSettings();
    preferences.setJavaScriptEnabled(true);
    preferences.setDomStorageEnabled(true);
    preferences.setAllowFileAccess(false);
    preferences.setAllowContentAccess(true);
    preferences.setSupportMultipleWindows(false);
    preferences.setMixedContentMode(WebSettings.MIXED_CONTENT_NEVER_ALLOW);
    CookieManager.getInstance().setAcceptThirdPartyCookies(browser, false);
    browser.setBackgroundColor(WorkspaceView.BACKGROUND);
    browser.setWebViewClient(new BrowserClient());
    browser.setWebChromeClient(new BrowserChrome());
    browser.setDownloadListener((url, agent, disposition, mime, size) -> {
      Uri address = Uri.parse(url);
      if (origin != null && origin.matches(address)) askDownload(address, agent, disposition, mime);
    });
    workspace = new WorkspaceView(this, browser, status);
    root.addView(workspace, new FrameLayout.LayoutParams(-1, -1));
  }

  void connect(ServerOrigin server) {
    getSharedPreferences(PREFS, MODE_PRIVATE).edit().putString(SERVER, server.toString()).apply();
    open(server, server.studio());
  }

  void openReview(Uri invite, ServerOrigin server) {
    open(server, invite.toString());
  }

  private void open(ServerOrigin server, String url) {
    if (browser != null && origin != null && !origin.equals(server)) {
      cancelFilePicker();
      closeFullscreen();
      destroyBrowser();
    }
    origin = server;
    entryUrl = url;
    if (browser == null) buildBrowser();
    mainFrameFailed = false;
    connectionStatus(R.string.connecting, false);
    browser.stopLoading();
    browser.loadUrl(url);
  }

  private void reload() {
    if (origin == null) {
      askServer();
    } else if (surfaceVisible && browser != null) {
      browser.reload();
    } else {
      open(origin, entryUrl);
    }
  }

  private void connectionStatus(int text, boolean allowRetry) {
    surfaceVisible = false;
    workspace.showWorkspace(false);
    status.setVisibility(View.VISIBLE);
    message.setText(text);
    settings.setText(origin == null ? R.string.connect : R.string.change_server);
    retry.setVisibility(allowRetry ? View.VISIBLE : View.GONE);
  }

  private void openWorkspace() {
    surfaceVisible = true;
    status.setVisibility(View.GONE);
    workspace.showWorkspace(true);
  }

  private void askServer() {
    askAddress(false);
  }

  private void askAddress(boolean reviewLink) {
    var input = new EditText(this);
    input.setSingleLine(true);
    input.setInputType(InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_VARIATION_URI);
    input.setHint(reviewLink ? R.string.review_hint : R.string.server_hint);
    if (!reviewLink && origin != null) input.setText(origin.toString());
    var panel = new FrameLayout(this);
    panel.setPadding(dp(20), 0, dp(20), 0);
    panel.addView(input, new FrameLayout.LayoutParams(-1, -2));
    AlertDialog dialog = new AlertDialog.Builder(this)
        .setTitle(reviewLink ? R.string.open_review : R.string.server_title)
        .setView(panel).setNegativeButton(R.string.cancel, null)
        .setPositiveButton(reviewLink ? R.string.open_link : R.string.connect, null).create();
    dialog.setOnShowListener(ignored -> dialog.getButton(AlertDialog.BUTTON_POSITIVE)
        .setOnClickListener(view -> {
          String address = input.getText().toString().trim();
          Uri invite = reviewLink ? Uri.parse(address) : null;
          ServerOrigin requested = reviewLink ? ServerOrigin.forReviewLink(invite) : ServerOrigin.parse(address);
          if (requested == null) {
            input.setError(getString(reviewLink ? R.string.review_error : R.string.server_error));
          } else {
            dialog.dismiss();
            if (reviewLink) openReview(invite, requested);
            else connect(requested);
          }
        }));
    dialog.show();
  }

  private void back() {
    if (fullscreen != null) {
      closeFullscreen();
    } else if (surfaceVisible && browser != null && browser.canGoBack()) {
      browser.goBack();
    } else {
      new AlertDialog.Builder(this).setTitle(R.string.app_name)
          .setItems(new String[]{getString(R.string.change_server), getString(R.string.open_review),
              getString(R.string.reload),
              getString(R.string.leave)}, (dialog, choice) -> {
                if (choice == 0) askServer();
                else if (choice == 1) askAddress(true);
                else if (choice == 2) reload();
                else finish();
              }).show();
    }
  }

  @Override
  public void onBackPressed() {
    back();
  }

  @Override
  protected void onPause() {
    if (browser != null) browser.onPause();
    super.onPause();
  }

  @Override
  protected void onResume() {
    super.onResume();
    if (browser != null) browser.onResume();
  }

  @Override
  protected void onDestroy() {
    cancelFilePicker();
    closeFullscreen();
    if (browser != null) destroyBrowser();
    io.shutdown();
    super.onDestroy();
  }

  private void destroyBrowser() {
    workspace.removeView(browser);
    root.removeView(workspace);
    workspace.removeView(status);
    workspace.release();
    browser.destroy();
    browser = null;
  }

  private void askDownload(Uri url, String agent, String disposition, String mime) {
    if (pendingSave != null) return;
    var item = Documents.export(url, disposition, mime, agent);
    pendingSave = item;
    try {
      startActivityForResult(new Intent(Intent.ACTION_CREATE_DOCUMENT)
          .addCategory(Intent.CATEGORY_OPENABLE).setType(item.mime())
          .putExtra(Intent.EXTRA_TITLE, item.name()), SAVE_EXPORT);
    } catch (ActivityNotFoundException ignored) {
      pendingSave = null;
      notifyUser(R.string.download_failed);
    }
  }

  @Override
  protected void onActivityResult(int request, int result, Intent data) {
    super.onActivityResult(request, result, data);
    if (request == OPEN_DOCUMENT) {
      var reply = fileReply;
      fileReply = null;
      if (reply != null) reply.onReceiveValue(result == RESULT_OK ? Documents.selected(data) : null);
    } else if (request == SAVE_EXPORT) {
      var item = pendingSave;
      pendingSave = null;
      Uri destination = data == null ? null : data.getData();
      if (result == RESULT_OK && item != null && destination != null
          && "content".equals(destination.getScheme())) {
        io.execute(() -> {
          try {
            Documents.save(getApplicationContext(), item, destination);
            runOnUiThread(() -> Toast.makeText(this, getString(R.string.download_saved, item.name()), Toast.LENGTH_SHORT).show());
          } catch (IOException | RuntimeException error) {
            runOnUiThread(() -> notifyUser(R.string.download_failed));
          }
        });
      }
    }
  }

  private void cancelFilePicker() {
    if (fileReply != null) {
      fileReply.onReceiveValue(null);
      fileReply = null;
    }
  }

  private void notifyUser(int resource) {
    Toast.makeText(this, resource, Toast.LENGTH_SHORT).show();
  }

  private void closeFullscreen() {
    if (fullscreen == null) return;
    root.removeView(fullscreen);
    fullscreen = null;
    workspace.setVisibility(View.VISIBLE);
    var callback = fullscreenReply;
    fullscreenReply = null;
    if (callback != null) callback.onCustomViewHidden();
  }

  private final class BrowserClient extends WebViewClient {
    @Override
    public boolean shouldOverrideUrlLoading(WebView view, WebResourceRequest request) {
      Uri address = request.getUrl();
      if (origin != null && origin.matches(address)) return false;
      if (request.isForMainFrame() && request.hasGesture() && "https".equalsIgnoreCase(address.getScheme())) {
        try {
          startActivity(new Intent(Intent.ACTION_VIEW, address));
        } catch (ActivityNotFoundException ignored) {
          notifyUser(R.string.external_link_failed);
        }
      }
      return true;
    }

    @Override
    public void onPageStarted(WebView view, String url, android.graphics.Bitmap favicon) {
      mainFrameFailed = false;
    }

    @Override
    public void onPageCommitVisible(WebView view, String url) {
      if (!mainFrameFailed && origin != null && origin.matches(Uri.parse(url))) openWorkspace();
    }

    @Override
    public void onReceivedError(WebView view, WebResourceRequest request, WebResourceError error) {
      if (request.isForMainFrame()) failed();
    }

    @Override
    public void onReceivedHttpError(WebView view, WebResourceRequest request, WebResourceResponse error) {
      if (request.isForMainFrame() && error.getStatusCode() >= 500) failed();
    }

    @Override
    public boolean onRenderProcessGone(WebView view, RenderProcessGoneDetail detail) {
      cancelFilePicker();
      closeFullscreen();
      destroyBrowser();
      buildBrowser();
      failed();
      return true;
    }

    private void failed() {
      mainFrameFailed = true;
      connectionStatus(R.string.connection_lost, true);
    }
  }

  private final class BrowserChrome extends WebChromeClient {
    @Override
    public boolean onShowFileChooser(WebView view, ValueCallback<Uri[]> reply, FileChooserParams parameters) {
      cancelFilePicker();
      Uri current = view.getUrl() == null ? null : Uri.parse(view.getUrl());
      if (origin == null || !origin.matches(current)) {
        reply.onReceiveValue(null);
        return true;
      }
      fileReply = reply;
      try {
        startActivityForResult(Documents.open(parameters), OPEN_DOCUMENT);
      } catch (ActivityNotFoundException ignored) {
        cancelFilePicker();
        notifyUser(R.string.file_picker_failed);
      }
      return true;
    }

    @Override
    public void onShowCustomView(View view, CustomViewCallback callback) {
      if (fullscreen != null) {
        callback.onCustomViewHidden();
        return;
      }
      fullscreen = view;
      fullscreenReply = callback;
      root.addView(view, new FrameLayout.LayoutParams(-1, -1));
      workspace.setVisibility(View.INVISIBLE);
    }

    @Override
    public void onHideCustomView() {
      closeFullscreen();
    }
  }

  WebView browser() {
    return browser;
  }

  boolean surfaceVisible() {
    return surfaceVisible;
  }

  private int dp(int value) {
    return Math.round(value * getResources().getDisplayMetrics().density);
  }
}
