package local.adfree.browser;

import android.content.Context;
import android.content.SharedPreferences;
import android.net.Uri;
import android.webkit.WebResourceRequest;
import android.webkit.WebResourceResponse;

import java.io.BufferedReader;
import java.io.ByteArrayInputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.OutputStreamWriter;
import java.io.Writer;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Map;
import java.util.Set;

/**
 * Ad blocking for the WebView: domain rules from uBlock Origin, EasyList,
 * Peter Lowe and ABPindo, plus YouTube ad endpoints. A blocked request gets a
 * harmless local answer (blank 2x2 image, empty script, empty body) instead of
 * an error, so anti-adblock scripts that check "did the ad load?" see success.
 */
public class AdBlocker {
    static final String[] LISTS = {
        "https://pgl.yoyo.org/adservers/serverlist.php?hostformat=hosts&showintro=0&mimetype=plaintext",
        "https://easylist.to/easylist/easylist.txt",
        "https://easylist.to/easylist/easyprivacy.txt",
        "https://ublockorigin.github.io/uAssets/filters/filters.txt",
        "https://ublockorigin.github.io/uAssets/filters/quick-fixes.txt",
        "https://raw.githubusercontent.com/ABPindo/indonesianadblockrules/master/subscriptions/abpindo.txt",
    };
    static final long REFRESH_MS = 3L * 24 * 60 * 60 * 1000;

    // Paths that carry ads even on hosts we must not block (YouTube, Google).
    static final String[] AD_PATHS = {
        "youtube.com/pagead/", "youtube.com/api/stats/ads", "youtube.com/ptracking", "youtube.com/get_midroll_",
        "google.com/pagead/", "doubleclick.net/", "googlesyndication.com/", "googleadservices.com/",
    };
    static final Set<String> NEVER = new HashSet<>();
    static {
        for (String h : new String[] {"youtube.com", "m.youtube.com", "www.youtube.com", "youtubei.googleapis.com", "googlevideo.com",
            "ytimg.com", "i.ytimg.com", "google.com", "www.google.com", "accounts.google.com", "gstatic.com", "www.gstatic.com",
            "googleapis.com", "fonts.googleapis.com", "fonts.gstatic.com", "youtube-nocookie.com"}) NEVER.add(h);
    }

    static final byte[] BLANK_PNG = android.util.Base64.decode(
        "iVBORw0KGgoAAAANSUhEUgAAAAIAAAACCAYAAABytg0kAAAAC0lEQVR4nGNgQAcAABIAAXfx+gAAAAAASUVORK5CYII=", 0);

    private volatile Set<String> blocked = new HashSet<>();
    private volatile Set<String> allowed = new HashSet<>();
    private volatile String cosmetic = "";
    private final Context ctx;
    private final SharedPreferences prefs;
    public volatile int total;

    private static AdBlocker shared;

    /** One blocker for every window of the app (they share lists, counters and the allowlist). */
    public static synchronized AdBlocker shared(Context ctx) {
        if (shared == null) { shared = new AdBlocker(ctx); shared.init(); }
        return shared;
    }

    public AdBlocker(Context ctx) {
        this.ctx = ctx.getApplicationContext();
        this.prefs = ctx.getSharedPreferences("adfree", Context.MODE_PRIVATE);
        this.total = prefs.getInt("totalBlocked", 0);
    }

    /** Loads the cached lists (or the ones bundled in the APK); refreshes in the background. */
    public void init() {
        new Thread(() -> {
            File cache = new File(ctx.getFilesDir(), "blocklist.txt");
            try (InputStream in = cache.exists() ? new FileInputStream(cache) : ctx.getAssets().open("blocklist.txt")) {
                loadCompiled(in);
            } catch (Exception ignored) { }
            try (InputStream in = ctx.getAssets().open("cosmetic.css")) {
                cosmetic = readAll(in);
            } catch (Exception ignored) { }
            if (System.currentTimeMillis() - prefs.getLong("listsUpdated", 0) > REFRESH_MS) refresh();
        }, "adblock-init").start();
    }

    /** Downloads the lists again and rebuilds the domain sets. */
    public boolean refresh() {
        Set<String> b = new HashSet<>();
        Set<String> a = new HashSet<>();
        int ok = 0;
        for (String list : LISTS) {
            try {
                HttpURLConnection c = (HttpURLConnection) new URL(list).openConnection();
                c.setConnectTimeout(15000);
                c.setReadTimeout(30000);
                try (BufferedReader r = new BufferedReader(new InputStreamReader(c.getInputStream(), StandardCharsets.UTF_8))) {
                    String line;
                    while ((line = r.readLine()) != null) parseLine(line, b, a);
                }
                ok++;
            } catch (Exception ignored) { }
        }
        if (ok == 0 || b.size() < 1000) return false;
        blocked = b;
        allowed = a;
        try (Writer w = new OutputStreamWriter(new FileOutputStream(new File(ctx.getFilesDir(), "blocklist.txt")), StandardCharsets.UTF_8)) {
            for (String d : b) w.write(d + "\n");
            for (String d : a) w.write("@" + d + "\n");
        } catch (Exception ignored) { }
        prefs.edit().putLong("listsUpdated", System.currentTimeMillis()).apply();
        return true;
    }

    private void loadCompiled(InputStream in) throws Exception {
        Set<String> b = new HashSet<>();
        Set<String> a = new HashSet<>();
        try (BufferedReader r = new BufferedReader(new InputStreamReader(in, StandardCharsets.UTF_8))) {
            String line;
            while ((line = r.readLine()) != null) {
                if (line.isEmpty()) continue;
                if (line.charAt(0) == '@') a.add(line.substring(1)); else b.add(line);
            }
        }
        blocked = b;
        allowed = a;
    }

    /** Same rules as android/build.mjs: domain-only network rules and hosts lines. */
    static void parseLine(String raw, Set<String> b, Set<String> a) {
        String line = raw.trim();
        if (line.isEmpty() || line.startsWith("!") || line.startsWith("[") || line.startsWith("#")) return;
        if (line.startsWith("127.0.0.1 ") || line.startsWith("0.0.0.0 ")) {
            String d = line.substring(line.indexOf(' ') + 1).trim().toLowerCase();
            int sp = d.indexOf(' ');
            if (sp > 0) d = d.substring(0, sp);
            if (d.indexOf('.') > 0 && !"localhost".equals(d)) b.add(d);
            return;
        }
        boolean exception = line.startsWith("@@");
        if (exception) line = line.substring(2);
        if (!line.startsWith("||")) return;
        int caret = line.indexOf('^');
        if (caret < 0) return;
        String domain = line.substring(2, caret).toLowerCase();
        String rest = line.substring(caret + 1);
        if (domain.isEmpty() || domain.indexOf('.') < 0 || domain.contains("*") || domain.contains("/")) return;
        if (!rest.isEmpty()) {
            if (!rest.startsWith("$")) return;
            for (String opt : rest.substring(1).split(",")) {
                String o = opt.trim();
                if (o.startsWith("domain=") || o.startsWith("redirect") || o.startsWith("removeparam") || o.equals("document")
                    || o.equals("popup") || o.startsWith("csp") || o.equals("important") && exception || o.startsWith("~")
                    || o.startsWith("denyallow") || o.startsWith("header") || o.startsWith("method") || o.startsWith("to=")) return;
            }
        }
        if (NEVER.contains(domain)) return;
        (exception ? a : b).add(domain);
    }

    boolean isBlockedHost(String host) {
        if (host == null) return false;
        host = host.toLowerCase();
        for (String h = host; h != null; h = parent(h)) {
            if (allowed.contains(h)) return false;
            if (NEVER.contains(h)) return false;
        }
        for (String h = host; h != null; h = parent(h)) if (blocked.contains(h)) return true;
        return false;
    }

    private static String parent(String h) {
        int i = h.indexOf('.');
        if (i < 0) return null;
        String p = h.substring(i + 1);
        return p.indexOf('.') < 0 ? null : p;
    }

    boolean isAdUrl(Uri url) {
        String host = url.getHost();
        if (isBlockedHost(host)) return true;
        String s = url.toString();
        for (String p : AD_PATHS) if (s.contains(p)) return true;
        return false;
    }

    /** Returns a stand-in answer for an ad request, or null to load it normally. */
    public WebResourceResponse intercept(WebResourceRequest req, String pageUrl) {
        if (req.isForMainFrame()) return null;
        Uri url = req.getUrl();
        String scheme = url.getScheme();
        if (!"http".equals(scheme) && !"https".equals(scheme)) return null;
        if (isSiteAllowed(pageUrl)) return null;
        // Requests to the page's own site that only a generic path rule matches
        // are usually bait files the site uses to detect blockers: let them load.
        boolean hostRule = isBlockedHost(url.getHost());
        if (!hostRule) {
            if (!isAdUrl(url)) return null;
            if (sameSite(url.getHost(), pageUrl) && !isGoogleAdPath(url)) return null;
        }
        count();
        return standIn(url, req.getRequestHeaders());
    }

    private static boolean isGoogleAdPath(Uri url) {
        String h = url.getHost() == null ? "" : url.getHost();
        return h.endsWith("youtube.com") || h.endsWith("google.com");
    }

    static boolean sameSite(String host, String pageUrl) {
        try {
            String page = Uri.parse(pageUrl).getHost();
            if (host == null || page == null) return false;
            return base(host).equals(base(page));
        } catch (Exception e) { return false; }
    }

    private static String base(String h) {
        String[] p = h.split("\\.");
        if (p.length <= 2) return h;
        String last2 = p[p.length - 2] + "." + p[p.length - 1];
        // co.id, ac.id, com.au, … keep three labels
        if (p[p.length - 2].length() <= 3 && p.length >= 3) return p[p.length - 3] + "." + last2;
        return last2;
    }

    private static WebResourceResponse standIn(Uri url, Map<String, String> reqHeaders) {
        String path = url.getPath() == null ? "" : url.getPath().toLowerCase();
        String accept = reqHeaders == null ? "" : String.valueOf(reqHeaders.get("Accept"));
        Map<String, String> h = new HashMap<>();
        h.put("Access-Control-Allow-Origin", reqHeaders != null && reqHeaders.get("Origin") != null ? reqHeaders.get("Origin") : "*");
        h.put("Access-Control-Allow-Credentials", "true");
        h.put("Cache-Control", "no-store");
        if (accept.startsWith("image/") || path.matches(".*\\.(png|jpe?g|gif|webp|svg|ico|bmp)$")) {
            return new WebResourceResponse("image/png", null, 200, "OK", h, new ByteArrayInputStream(BLANK_PNG));
        }
        if (path.endsWith(".js") || accept.contains("javascript")) {
            return new WebResourceResponse("text/javascript", "utf-8", 200, "OK", h, new ByteArrayInputStream(new byte[0]));
        }
        if (path.endsWith(".css")) return new WebResourceResponse("text/css", "utf-8", 200, "OK", h, new ByteArrayInputStream(new byte[0]));
        if (accept.contains("text/html")) return new WebResourceResponse("text/html", "utf-8", 200, "OK", h, new ByteArrayInputStream(new byte[0]));
        return new WebResourceResponse("text/plain", "utf-8", 200, "OK", h, new ByteArrayInputStream(new byte[0]));
    }

    private int pending;
    private void count() {
        total++;
        if (++pending >= 20) { pending = 0; prefs.edit().putInt("totalBlocked", total).apply(); }
    }
    public void save() { prefs.edit().putInt("totalBlocked", total).apply(); }

    // -------- per-site switch
    public Set<String> allowlist() { return new HashSet<>(prefs.getStringSet("allowlist", new HashSet<>())); }

    public boolean isSiteAllowed(String pageUrl) {
        if (pageUrl == null) return false;
        String host = Uri.parse(pageUrl).getHost();
        if (host == null) return false;
        host = host.replaceFirst("^www\\.", "");
        for (String d : prefs.getStringSet("allowlist", new HashSet<>())) if (host.equals(d) || host.endsWith("." + d)) return true;
        return false;
    }

    public boolean toggleSite(String pageUrl) {
        String host = Uri.parse(pageUrl).getHost();
        if (host == null) return false;
        host = host.replaceFirst("^www\\.", "");
        Set<String> s = allowlist();
        boolean nowAllowed;
        if (s.contains(host)) { s.remove(host); nowAllowed = false; } else { s.add(host); nowAllowed = true; }
        prefs.edit().putStringSet("allowlist", s).apply();
        return nowAllowed;
    }

    public void removeAllowed(String domain) {
        Set<String> s = allowlist();
        s.remove(domain);
        prefs.edit().putStringSet("allowlist", s).apply();
    }

    /** The global "Blokir iklan" switch in Setelan. */
    public boolean enabled() { return prefs.getBoolean("blockAds", true); }

    public String cosmeticCss() { return cosmetic; }

    static String readAll(InputStream in) throws Exception {
        StringBuilder sb = new StringBuilder();
        try (BufferedReader r = new BufferedReader(new InputStreamReader(in, StandardCharsets.UTF_8))) {
            char[] buf = new char[8192];
            int n;
            while ((n = r.read(buf)) > 0) sb.append(buf, 0, n);
        }
        return sb.toString();
    }

    public int domains() { return blocked.size(); }
}
