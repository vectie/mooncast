package dev.vectie.mooncast.studio;

import android.content.ClipData;
import android.content.Context;
import android.content.Intent;
import android.net.Uri;
import android.webkit.CookieManager;
import android.webkit.MimeTypeMap;
import android.webkit.URLUtil;
import android.webkit.WebChromeClient;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.ArrayList;

final class Documents {
  record Export(Uri url, String name, String mime, String cookie, String userAgent) {}

  private Documents() {}

  static Intent open(WebChromeClient.FileChooserParams parameters) {
    var types = new ArrayList<String>();
    for (String group : parameters.getAcceptTypes()) {
      for (String item : group.split(",")) {
        String type = item.trim();
        if (type.startsWith(".")) {
          type = MimeTypeMap.getSingleton().getMimeTypeFromExtension(type.substring(1));
        }
        if (type != null && type.contains("/") && !types.contains(type)) types.add(type);
      }
    }
    return new Intent(Intent.ACTION_OPEN_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE)
        .setType(types.size() == 1 ? types.get(0) : "*/*")
        .putExtra(Intent.EXTRA_MIME_TYPES, types.size() > 1 ? types.toArray(new String[0]) : null)
        .putExtra(Intent.EXTRA_ALLOW_MULTIPLE,
            parameters.getMode() == WebChromeClient.FileChooserParams.MODE_OPEN_MULTIPLE);
  }

  static Uri[] selected(Intent data) {
    if (data == null) return null;
    var selected = new ArrayList<Uri>();
    ClipData list = data.getClipData();
    if (list == null) {
      addContent(data.getData(), selected);
    } else {
      for (int index = 0; index < list.getItemCount(); index++) {
        addContent(list.getItemAt(index).getUri(), selected);
      }
    }
    return selected.isEmpty() ? null : selected.toArray(new Uri[0]);
  }

  private static void addContent(Uri uri, ArrayList<Uri> list) {
    if (uri != null && "content".equals(uri.getScheme())) list.add(uri);
  }

  static Export export(Uri url, String disposition, String mime, String userAgent) {
    String type = mime == null || mime.trim().isEmpty() ? "application/octet-stream" : mime.split(";", 2)[0];
    String filename = URLUtil.guessFileName(url.toString(), disposition, type)
        .replaceAll("[/\\\\\\p{Cntrl}]", "_");
    return new Export(url, filename, type, CookieManager.getInstance().getCookie(url.toString()), userAgent);
  }

  static void save(Context context, Export item, Uri target) throws IOException {
    HttpURLConnection connection = (HttpURLConnection) new URL(item.url().toString()).openConnection();
    connection.setInstanceFollowRedirects(false);
    connection.setConnectTimeout(12000);
    connection.setReadTimeout(20000);
    if (item.cookie() != null) connection.setRequestProperty("Cookie", item.cookie());
    if (item.userAgent() != null) connection.setRequestProperty("User-Agent", item.userAgent());
    try {
      if (connection.getResponseCode() != HttpURLConnection.HTTP_OK) throw new IOException("Export unavailable");
      try (InputStream source = connection.getInputStream();
           OutputStream output = context.getContentResolver().openOutputStream(target, "wt")) {
        if (output == null) throw new IOException("Destination unavailable");
        byte[] buffer = new byte[65536];
        for (int n; (n = source.read(buffer)) != -1;) {
          output.write(buffer, 0, n);
        }
      }
    } finally {
      connection.disconnect();
    }
  }
}
