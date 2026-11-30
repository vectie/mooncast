package dev.vectie.mooncast.studio;

import android.net.Uri;
import java.net.URI;
import java.net.URISyntaxException;
import java.util.Locale;

record ServerOrigin(String scheme, String host, int port) {
  static ServerOrigin parse(String value) {
    try {
      URI uri = new URI(value.trim());
      String scheme = uri.getScheme();
      String host = uri.getHost();
      if (scheme == null || host == null || uri.getRawUserInfo() != null
          || uri.getRawQuery() != null || uri.getRawFragment() != null
          || !uri.getPath().isEmpty() && !"/".equals(uri.getPath())) {
        return null;
      }
      scheme = scheme.toLowerCase(Locale.ROOT);
      host = host.toLowerCase(Locale.ROOT);
      int port = uri.getPort();
      if (port == 0 || port > 65535) return null;
      boolean loopback = host.equals("localhost") || host.equals("127.0.0.1");
      if (!scheme.equals("https") && !(loopback && scheme.equals("http"))) {
        return null;
      }
      return new ServerOrigin(scheme, host, resolvedPort(scheme, port));
    } catch (URISyntaxException ignored) {
      return null;
    }
  }

  boolean matches(Uri uri) {
    return uri != null && scheme.equalsIgnoreCase(uri.getScheme())
        && host.equalsIgnoreCase(uri.getHost()) && uri.getEncodedUserInfo() == null
        && resolvedPort(scheme, uri.getPort()) == port;
  }

  static ServerOrigin forReviewLink(Uri uri) {
    if (uri == null || uri.getEncodedAuthority() == null || uri.getEncodedUserInfo() != null
        || uri.getEncodedQuery() != null || uri.getEncodedFragment() != null) return null;
    String path = uri.getEncodedPath();
    if (path == null || !path.matches("(?:/apps/mooncast)?/client/[A-Za-z0-9_-]+")) return null;
    return parse(uri.getScheme() + "://" + uri.getEncodedAuthority());
  }

  private static int resolvedPort(String scheme, int port) {
    return port >= 0 ? port : scheme.equals("https") ? 443 : 80;
  }

  String studio() {
    return this + "/apps/mooncast/studio";
  }

  @Override
  public String toString() {
    String authority = host.contains(":") && !host.startsWith("[") ? "[" + host + "]" : host;
    return scheme + "://" + authority + (port == resolvedPort(scheme, -1) ? "" : ":" + port);
  }
}
