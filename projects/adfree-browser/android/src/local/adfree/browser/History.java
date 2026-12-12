package local.adfree.browser;

import android.content.Context;
import android.net.Uri;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.File;
import java.io.FileOutputStream;
import java.io.FileInputStream;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

/**
 * Browsing history and typed searches of one account, shared by every window
 * of the app. Used for the suggestions under the address bar and the history
 * screen. Kept in a JSON file in the app's private storage.
 */
public class History {
    public static class Item {
        public final boolean search;
        public final String key;   // the search text, or the page address
        public String title;
        public int count;
        public long last;
        Item(boolean search, String key, String title, int count, long last) {
            this.search = search; this.key = key; this.title = title; this.count = count; this.last = last;
        }
    }

    private static final Map<String, History> BY_PROFILE = new HashMap<>();

    public static synchronized History get(Context ctx, String profileId) {
        History h = BY_PROFILE.get(profileId);
        if (h == null) { h = new History(new File(ctx.getApplicationContext().getFilesDir(), "history_" + profileId + ".json")); BY_PROFILE.put(profileId, h); }
        return h;
    }

    private final File file;
    private final LinkedHashMap<String, Item> pages = new LinkedHashMap<>();
    private final LinkedHashMap<String, Item> searches = new LinkedHashMap<>();
    private volatile boolean dirty;

    private History(File file) {
        this.file = file;
        try (FileInputStream in = new FileInputStream(file)) {
            JSONObject o = new JSONObject(AdBlocker.readAll(in));
            JSONArray p = o.optJSONArray("pages");
            if (p != null) for (int i = 0; i < p.length(); i++) {
                JSONObject x = p.getJSONObject(i);
                pages.put(x.getString("u"), new Item(false, x.getString("u"), x.optString("t"), x.optInt("n", 1), x.optLong("l")));
            }
            JSONArray s = o.optJSONArray("searches");
            if (s != null) for (int i = 0; i < s.length(); i++) {
                JSONObject x = s.getJSONObject(i);
                searches.put(norm(x.getString("q")), new Item(true, x.getString("q"), "", x.optInt("n", 1), x.optLong("l")));
            }
        } catch (Exception ignored) { }
    }

    static String norm(String s) { return s.trim().replaceAll("\\s+", " ").toLowerCase(Locale.ROOT); }

    /** "https://www.example.com/a" -> "example.com/a" */
    public static String bare(String url) {
        String s = url.replaceFirst("(?i)^https?://", "").replaceFirst("^www\\.", "");
        return s.endsWith("/") ? s.substring(0, s.length() - 1) : s;
    }

    /** The query of a search results page (Google, Bing, Brave, DuckDuckGo), or null. */
    public static String searchQuery(String url) {
        try {
            Uri u = Uri.parse(url);
            String h = u.getHost();
            if (h == null) return null;
            String p = u.getPath() == null ? "" : u.getPath();
            boolean engine = (h.matches("(.*\\.)?google\\.[a-z.]+") && p.startsWith("/search"))
                || (h.endsWith("bing.com") && p.startsWith("/search"))
                || (h.equals("search.brave.com") && p.startsWith("/search"))
                || (h.endsWith("duckduckgo.com") && (p.equals("/") || p.isEmpty()));
            if (!engine) return null;
            String q = u.getQueryParameter("q");
            return q == null || q.trim().isEmpty() ? null : q.trim();
        } catch (Exception e) { return null; }
    }

    public synchronized void visit(String url, String title) {
        if (url == null || !url.matches("(?i)^https?://.*")) return;
        String q = searchQuery(url);
        if (q != null) { search(q); return; }
        if (url.matches("(?i)^https?://(www\\.)?google\\.[a-z.]+/sorry/.*")) return; // Google's robot check
        long now = System.currentTimeMillis();
        Item it = pages.remove(url);
        if (it == null) it = new Item(false, url, title == null ? "" : title, 0, now);
        // a reload within a minute is not a new visit
        if (now - it.last > 60000 || it.count == 0) it.count++;
        it.last = now;
        if (title != null && !title.isEmpty()) it.title = title;
        pages.put(url, it);
        dirty = true;
    }

    public synchronized void title(String url, String title) {
        Item it = url == null ? null : pages.get(url);
        if (it != null && title != null && !title.isEmpty() && !title.equals(it.title)) { it.title = title; dirty = true; }
    }

    public synchronized void search(String q) {
        String k = norm(q);
        if (k.isEmpty()) return;
        long now = System.currentTimeMillis();
        Item it = searches.remove(k);
        if (it == null) it = new Item(true, q.trim(), "", 0, now);
        if (now - it.last > 5000 || it.count == 0) it.count++;
        it.last = now;
        searches.put(k, it);
        dirty = true;
    }

    public synchronized void remove(boolean search, String key) {
        if (search) searches.remove(norm(key)); else pages.remove(key);
        dirty = true;
        save();
    }

    public synchronized void clear() {
        pages.clear();
        searches.clear();
        dirty = true;
        save();
    }

    /** Everything, newest first (for the history screen). */
    public synchronized List<Item> all() {
        List<Item> l = new ArrayList<>(pages.values());
        l.addAll(searches.values());
        Collections.sort(l, (a, b) -> Long.compare(b.last, a.last));
        return l;
    }

    /**
     * Suggestions for what is typed in the address bar. Empty text: recent
     * searches and pages. Otherwise the best matches, ranked by how the text
     * matches (start of the search / site name first), how often and how
     * recently it was used.
     */
    public synchronized List<Item> suggest(String text) {
        String q = norm(text);
        long now = System.currentTimeMillis();
        List<Item> out = new ArrayList<>();
        final Map<Item, Double> score = new HashMap<>();
        for (Item it : searches.values()) {
            double m = match(q, norm(it.key), null);
            if (m > 0 && !(q.equals(norm(it.key)))) { out.add(it); score.put(it, m * rank(it, now) * 1.15); }
        }
        for (Item it : pages.values()) {
            double m = match(q, bare(it.key).toLowerCase(Locale.ROOT), it.title == null ? null : it.title.toLowerCase(Locale.ROOT));
            if (m > 0) { out.add(it); score.put(it, m * rank(it, now)); }
        }
        if (q.isEmpty()) Collections.sort(out, (a, b) -> Long.compare(b.last, a.last));
        else Collections.sort(out, (a, b) -> Double.compare(score.get(b), score.get(a)));
        return out;
    }

    static double rank(Item it, long now) {
        double days = Math.max(0, (now - it.last) / 86400000.0);
        return (1 + Math.log(1 + it.count)) / (1 + days / 7);
    }

    /** 0 = no match; higher = better. */
    static double match(String q, String main, String title) {
        if (q.isEmpty()) return 1;
        if (main.startsWith(q)) return 6;
        int i = main.indexOf(q);
        if (i > 0 && !Character.isLetterOrDigit(main.charAt(i - 1))) return 4;
        if (title != null) {
            if (title.startsWith(q)) return 3.5;
            int j = title.indexOf(q);
            if (j > 0 && !Character.isLetterOrDigit(title.charAt(j - 1))) return 3;
        }
        if (i > 0) return 2;
        if (title != null && title.contains(q)) return 1.5;
        // every word appears somewhere
        String all = main + " " + (title == null ? "" : title);
        for (String w : q.split(" ")) if (!all.contains(w)) return 0;
        return 1;
    }

    /** Writes the file if anything changed (called from a background thread). */
    public void save() {
        if (!dirty) return;
        String json;
        synchronized (this) {
            try {
                JSONArray p = new JSONArray();
                for (Item it : pages.values()) p.put(new JSONObject().put("u", it.key).put("t", it.title).put("n", it.count).put("l", it.last));
                JSONArray s = new JSONArray();
                for (Item it : searches.values()) s.put(new JSONObject().put("q", it.key).put("n", it.count).put("l", it.last));
                json = new JSONObject().put("pages", p).put("searches", s).toString();
                dirty = false;
            } catch (Exception e) { return; }
        }
        final String data = json;
        new Thread(() -> {
            synchronized (file) {
                File tmp = new File(file.getPath() + ".tmp");
                try (FileOutputStream out = new FileOutputStream(tmp)) {
                    out.write(data.getBytes(StandardCharsets.UTF_8));
                    out.getFD().sync();
                } catch (Exception e) { return; }
                tmp.renameTo(file);
            }
        }, "history-save").start();
    }
}
