package local.adfree.browser;

import android.animation.ObjectAnimator;
import android.app.Activity;
import android.app.ActivityManager;
import android.app.AlertDialog;
import android.app.DownloadManager;
import android.content.ActivityNotFoundException;
import android.content.ClipData;
import android.content.ClipboardManager;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.content.res.Configuration;
import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.os.Environment;
import android.os.Handler;
import android.os.Looper;
import android.text.Editable;
import android.text.InputType;
import android.text.TextUtils;
import android.text.TextWatcher;
import android.util.Base64;
import android.util.TypedValue;
import android.view.Gravity;
import android.view.KeyEvent;
import android.view.MotionEvent;
import android.view.View;
import android.view.ViewGroup;
import android.view.WindowManager;
import android.view.animation.DecelerateInterpolator;
import android.view.animation.OvershootInterpolator;
import android.view.inputmethod.EditorInfo;
import android.view.inputmethod.InputMethodManager;
import android.webkit.CookieManager;
import android.webkit.JavascriptInterface;
import android.webkit.MimeTypeMap;
import android.webkit.URLUtil;
import android.webkit.ValueCallback;
import android.webkit.WebChromeClient;
import android.webkit.WebResourceRequest;
import android.webkit.WebResourceResponse;
import android.webkit.WebSettings;
import android.webkit.WebStorage;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.BaseAdapter;
import android.widget.EditText;
import android.widget.FrameLayout;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.ListView;
import android.widget.ProgressBar;
import android.widget.TextView;
import android.widget.Toast;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.util.ArrayDeque;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class MainActivity extends Activity {
    static final String HOME = "file:///android_asset/home.html";
    static final String UI_PAGE = "file:///android_asset/ui.html";
    static final String LOGIN_URL = "https://accounts.google.com/ServiceLogin?continue=https%3A%2F%2Fwww.google.com%2F";
    static final String ADD_LOGIN_URL = "https://accounts.google.com/AddSession?continue=https%3A%2F%2Fwww.google.com%2F";
    static final String FIREFOX_UA = "Mozilla/5.0 (Android 14; Mobile; rv:145.0) Gecko/145.0 Firefox/145.0";
    static final String DESKTOP_UA = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36";
    static final int PICK_BG = 41;
    static final int PICK_FILE = 42;
    static final String[] COLORS = {"#2f6fed", "#138a4b", "#c2410c", "#9333ea", "#db2777", "#0e7490", "#a16207", "#475569"};
    static final String[][] ENGINES = {
        {"google", "Google", "https://www.google.com/search?q="},
        {"bing", "Bing", "https://www.bing.com/search?q="},
        {"brave", "Brave Search", "https://search.brave.com/search?q="},
        {"duckduckgo", "DuckDuckGo", "https://duckduckgo.com/?q="},
    };

    class Tab {
        final int id = nextTabId++;
        WebView web;
        volatile String title = "Tab baru";
        volatile String url = HOME;
        volatile int blocked;
        volatile String thumb;
        volatile String favicon;
        boolean desktop;
    }

    int nextTabId = 1;
    final List<Tab> tabs = new ArrayList<>();
    final ArrayDeque<String> closed = new ArrayDeque<>();
    Tab current;
    AdBlocker blocker;
    SharedPreferences prefs;
    String profileId;
    String youtubeJs = "";
    String ytCss = "";
    String mobileUa;
    volatile boolean canBack;
    volatile boolean canForward;

    FrameLayout stage;
    FrameLayout content;
    FrameLayout fullscreen;
    WebView ui;
    LinearLayout bar;
    LinearLayout findBar;
    EditText address;
    EditText findInput;
    TextView findCount;
    TextView shield;
    TextView tabCount;
    ProgressBar progress;
    View customView;
    WebChromeClient.CustomViewCallback customCallback;
    ValueCallback<Uri[]> fileCallback;
    int lastShield = -1;
    History history;
    ListView suggestList;
    SuggestAdapter suggestAdapter;
    boolean addressEdited;
    boolean wantAddress;
    int windowNumber = 1;
    static int windowsOpened = 1;
    final Runnable saveHistory = () -> { if (history != null) history.save(); };

    /** True in a second window (WindowActivity): its tabs are not saved over the main window's. */
    boolean isWindow() { return false; }

    int dp(float v) { return (int) TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_DIP, v, getResources().getDisplayMetrics()); }
    boolean dark() { return (getResources().getConfiguration().uiMode & Configuration.UI_MODE_NIGHT_MASK) == Configuration.UI_MODE_NIGHT_YES; }
    int c(String light, String night) { return Color.parseColor(dark() ? night : light); }

    // ================================================================== start
    @Override
    protected void onCreate(Bundle state) {
        super.onCreate(state);
        prefs = getSharedPreferences("adfree", MODE_PRIVATE);
        profileId = ensureProfiles();
        // Every account keeps its own cookies, logins and storage.
        if (Build.VERSION.SDK_INT >= 28 && !"default".equals(profileId)) {
            try { WebView.setDataDirectorySuffix("p_" + profileId); } catch (Exception ignored) { }
        }
        if ((getApplicationInfo().flags & android.content.pm.ApplicationInfo.FLAG_DEBUGGABLE) != 0) WebView.setWebContentsDebuggingEnabled(true);
        blocker = AdBlocker.shared(this);
        history = History.get(this, profileId);
        try { youtubeJs = AdBlocker.readAll(getAssets().open("youtube.js")); } catch (Exception ignored) { }
        try { ytCss = AdBlocker.readAll(getAssets().open("youtube.css")); } catch (Exception ignored) { }
        buildUi();
        CookieManager.getInstance().setAcceptCookie(true);

        if (isWindow()) {
            windowNumber = ++windowsOpened;
            if (Build.VERSION.SDK_INT >= 21) setTaskDescription(new ActivityManager.TaskDescription("AdFree · Jendela " + windowNumber));
            String u = getIntent() == null ? null : getIntent().getStringExtra("url");
            boolean web = u != null && u.matches("(?i)^https?://.*");
            newTab(web ? u : HOME, true);
            if (!web) focusAddress();
            return;
        }

        String restored = prefs.getString("lastTabs_" + profileId, "");
        String intentUrl = urlFromIntent(getIntent());
        if (!restored.isEmpty()) for (String u : restored.split("\n")) if (!u.isEmpty()) newTab(u, false);
        if (intentUrl != null) openUrl(intentUrl);
        if (prefs.getBoolean("signInOnStart", false)) {
            prefs.edit().putBoolean("signInOnStart", false).apply();
            newTab(LOGIN_URL, true);
        }
        if (tabs.isEmpty()) newTab(HOME, true);
        if (current == null) select(tabs.get(tabs.size() - 1));
    }

    // ================================================================== UI
    void buildUi() {
        int bg = c("#ffffff", "#1d2024");
        int text = c("#1b1f24", "#e8eaed");
        int pill = c("#eef1f4", "#2a2e33");
        getWindow().setStatusBarColor(bg);
        getWindow().setNavigationBarColor(bg);
        if (Build.VERSION.SDK_INT >= 23 && !dark()) getWindow().getDecorView().setSystemUiVisibility(View.SYSTEM_UI_FLAG_LIGHT_STATUS_BAR);

        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setBackgroundColor(bg);

        FrameLayout top = new FrameLayout(this);
        bar = new LinearLayout(this);
        bar.setOrientation(LinearLayout.HORIZONTAL);
        bar.setGravity(Gravity.CENTER_VERTICAL);
        bar.setPadding(dp(4), dp(6), dp(2), dp(6));

        bar.addView(iconButton("M3 11.5 12 4l9 7.5M5.5 9.5V20h13V9.5", text, v -> { if (current != null) { current.web.loadUrl(HOME); } }), new LinearLayout.LayoutParams(dp(44), dp(44)));

        // Address pill: shield with the blocked count, then the address.
        LinearLayout omni = new LinearLayout(this);
        omni.setOrientation(LinearLayout.HORIZONTAL);
        omni.setGravity(Gravity.CENTER_VERTICAL);
        GradientDrawable obg = new GradientDrawable();
        obg.setCornerRadius(dp(24));
        obg.setColor(pill);
        omni.setBackground(obg);
        omni.setPadding(dp(6), 0, dp(12), 0);

        shield = new TextView(this);
        shield.setTypeface(Typeface.DEFAULT_BOLD);
        shield.setTextSize(12);
        shield.setGravity(Gravity.CENTER);
        shield.setPadding(dp(10), 0, dp(10), 0);
        shield.setMinWidth(dp(36));
        shield.setOnClickListener(v -> toggleSite());
        springy(shield);
        omni.addView(shield, new LinearLayout.LayoutParams(ViewGroup.LayoutParams.WRAP_CONTENT, dp(30)));

        address = new EditText(this);
        address.setSingleLine(true);
        address.setHint("Telusuri atau ketik alamat");
        address.setTextSize(15);
        address.setTextColor(text);
        address.setHintTextColor(c("#6b7480", "#8f98a3"));
        address.setBackground(null);
        // A text class is required: the variation alone (no class) made some
        // keyboards (Samsung, Gboard) open their secure/password keyboard.
        address.setInputType(InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_VARIATION_URI);
        address.setImeOptions(EditorInfo.IME_ACTION_GO);
        if (Build.VERSION.SDK_INT >= 26) address.setImportantForAutofill(View.IMPORTANT_FOR_AUTOFILL_NO);
        address.setSelectAllOnFocus(true);
        address.setPadding(dp(8), 0, 0, 0);
        address.setOnEditorActionListener((v, id, ev) -> {
            if (id == EditorInfo.IME_ACTION_GO || (ev != null && ev.getKeyCode() == KeyEvent.KEYCODE_ENTER)) { go(address.getText().toString()); return true; }
            return false;
        });
        address.addTextChangedListener(new TextWatcher() {
            public void beforeTextChanged(CharSequence s, int a, int b, int d) { }
            public void onTextChanged(CharSequence s, int a, int b, int d) { }
            public void afterTextChanged(Editable s) {
                if (!address.hasFocus()) return;
                addressEdited = true;
                showSuggestions(s.toString());
            }
        });
        address.setOnFocusChangeListener((v, has) -> {
            omni.animate().scaleX(has ? 1.02f : 1f).scaleY(has ? 1.04f : 1f).setDuration(220).setInterpolator(new OvershootInterpolator(2f)).start();
            if (has) { addressEdited = false; showSuggestions(""); } else hideSuggestions();
        });
        omni.addView(address, new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.MATCH_PARENT, 1));
        LinearLayout.LayoutParams olp = new LinearLayout.LayoutParams(0, dp(46), 1);
        olp.setMargins(dp(2), 0, dp(4), 0);
        bar.addView(omni, olp);

        tabCount = new TextView(this);
        tabCount.setGravity(Gravity.CENTER);
        tabCount.setTypeface(Typeface.DEFAULT_BOLD);
        tabCount.setTextSize(12);
        tabCount.setTextColor(text);
        GradientDrawable tbg = new GradientDrawable();
        tbg.setCornerRadius(dp(7));
        tbg.setStroke(dp(2), text);
        tabCount.setBackground(tbg);
        FrameLayout tabsBtn = new FrameLayout(this);
        tabsBtn.addView(tabCount, new FrameLayout.LayoutParams(dp(24), dp(24), Gravity.CENTER));
        tabsBtn.setOnClickListener(v -> openUi("tabs"));
        springy(tabsBtn);
        bar.addView(tabsBtn, new LinearLayout.LayoutParams(dp(44), dp(44)));

        bar.addView(iconButton("M12 5.5v.01M12 12v.01M12 18.5v.01", text, v -> openUi("menu")), new LinearLayout.LayoutParams(dp(44), dp(44)));
        top.addView(bar);

        // Find in page bar (replaces the toolbar while open).
        findBar = new LinearLayout(this);
        findBar.setOrientation(LinearLayout.HORIZONTAL);
        findBar.setGravity(Gravity.CENTER_VERTICAL);
        findBar.setPadding(dp(12), dp(6), dp(2), dp(6));
        findBar.setVisibility(View.GONE);
        findBar.setBackgroundColor(bg);
        findInput = new EditText(this);
        findInput.setSingleLine(true);
        findInput.setHint("Cari di halaman");
        findInput.setTextColor(text);
        findInput.setBackground(null);
        findInput.setInputType(InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_FLAG_NO_SUGGESTIONS);
        findInput.setImeOptions(EditorInfo.IME_ACTION_SEARCH);
        if (Build.VERSION.SDK_INT >= 26) findInput.setImportantForAutofill(View.IMPORTANT_FOR_AUTOFILL_NO);
        findInput.addTextChangedListener(new TextWatcher() {
            public void beforeTextChanged(CharSequence s, int a, int b, int d) { }
            public void onTextChanged(CharSequence s, int a, int b, int d) { if (current != null) current.web.findAllAsync(s.toString()); }
            public void afterTextChanged(Editable s) { }
        });
        findBar.addView(findInput, new LinearLayout.LayoutParams(0, dp(44), 1));
        findCount = new TextView(this);
        findCount.setTextColor(c("#5f6873", "#9aa3ad"));
        findCount.setPadding(dp(6), 0, dp(6), 0);
        findBar.addView(findCount);
        findBar.addView(iconButton("M6 15l6-6 6 6", text, v -> { if (current != null) current.web.findNext(false); }), new LinearLayout.LayoutParams(dp(44), dp(44)));
        findBar.addView(iconButton("M6 9l6 6 6-6", text, v -> { if (current != null) current.web.findNext(true); }), new LinearLayout.LayoutParams(dp(44), dp(44)));
        findBar.addView(iconButton("M6 6l12 12M18 6 6 18", text, v -> closeFind()), new LinearLayout.LayoutParams(dp(44), dp(44)));
        top.addView(findBar);
        root.addView(top, new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT));

        progress = new ProgressBar(this, null, android.R.attr.progressBarStyleHorizontal);
        progress.setMax(100);
        progress.setProgressTintList(android.content.res.ColorStateList.valueOf(Color.parseColor("#138a4b")));
        progress.setVisibility(View.INVISIBLE);
        root.addView(progress, new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, dp(3)));

        // Pages, with the address suggestions laid over them while typing.
        FrameLayout body = new FrameLayout(this);
        content = new FrameLayout(this);
        body.addView(content, new FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT));
        suggestList = new ListView(this);
        suggestList.setBackgroundColor(bg);
        suggestList.setDivider(null);
        suggestList.setVisibility(View.GONE);
        suggestList.setOverScrollMode(View.OVER_SCROLL_NEVER);
        suggestAdapter = new SuggestAdapter();
        suggestList.setAdapter(suggestAdapter);
        suggestList.setOnItemClickListener((parent, view, pos, id) -> {
            History.Item it = suggestAdapter.getItem(pos);
            if (it != null) go(it.key);
        });
        suggestList.setOnItemLongClickListener((parent, view, pos, id) -> {
            History.Item it = suggestAdapter.getItem(pos);
            if (it == null || it.count < 0) return false;
            dialog().setTitle(it.search ? it.key : (it.title == null || it.title.isEmpty() ? History.bare(it.key) : it.title))
                .setMessage("Hapus dari riwayat?")
                .setPositiveButton("Hapus", (d, w) -> { history.remove(it.search, it.key); showSuggestions(addressEdited ? address.getText().toString() : ""); })
                .setNegativeButton("Batal", null).show();
            return true;
        });
        // Scrolling the list puts the keyboard away so more rows show.
        suggestList.setOnScrollListener(new android.widget.AbsListView.OnScrollListener() {
            public void onScrollStateChanged(android.widget.AbsListView v, int state) { if (state == SCROLL_STATE_TOUCH_SCROLL) hideKeyboard(); }
            public void onScroll(android.widget.AbsListView v, int first, int visible, int total) { }
        });
        body.addView(suggestList, new FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT));
        root.addView(body, new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, 0, 1));

        stage = new FrameLayout(this);
        stage.setBackgroundColor(bg);
        stage.addView(root);

        // Menu, tab switcher, settings and accounts: one HTML layer on top.
        ui = new WebView(this);
        ui.setBackgroundColor(Color.TRANSPARENT);
        ui.getSettings().setJavaScriptEnabled(true);
        ui.getSettings().setAllowFileAccess(true);
        ui.addJavascriptInterface(new UiBridge(), "AF");
        ui.setWebViewClient(new WebViewClient() {
            @Override public boolean shouldOverrideUrlLoading(WebView v, WebResourceRequest r) { openUrl(r.getUrl().toString()); return true; }
        });
        ui.setVisibility(View.GONE);
        ui.loadUrl(UI_PAGE);
        stage.addView(ui, new FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT));

        fullscreen = new FrameLayout(this);
        fullscreen.setBackgroundColor(Color.BLACK);
        fullscreen.setVisibility(View.GONE);
        stage.addView(fullscreen);

        stage.setOnApplyWindowInsetsListener((v, insets) -> {
            int t;
            int b;
            if (Build.VERSION.SDK_INT >= 30) {
                android.graphics.Insets i = insets.getInsets(android.view.WindowInsets.Type.systemBars() | android.view.WindowInsets.Type.ime());
                t = i.top;
                b = i.bottom;
            } else {
                t = insets.getSystemWindowInsetTop();
                b = insets.getSystemWindowInsetBottom();
            }
            v.setPadding(0, customView != null ? 0 : t, 0, customView != null ? 0 : b);
            return insets;
        });
        setContentView(stage);
    }

    /** A round toolbar button drawn from an SVG-like path, with a springy press. */
    View iconButton(String path, int color, View.OnClickListener click) {
        ImageView v = new ImageView(this);
        v.setImageDrawable(new PathIcon(path, color, dp(2)));
        v.setScaleType(ImageView.ScaleType.CENTER);
        v.setPadding(dp(10), dp(10), dp(10), dp(10));
        v.setOnClickListener(click);
        springy(v);
        return v;
    }

    /** Shrinks on touch and bounces back on release. */
    void springy(View v) {
        v.setOnTouchListener((view, e) -> {
            if (e.getAction() == MotionEvent.ACTION_DOWN) view.animate().scaleX(.86f).scaleY(.86f).setDuration(90).start();
            else if (e.getAction() == MotionEvent.ACTION_UP || e.getAction() == MotionEvent.ACTION_CANCEL)
                view.animate().scaleX(1f).scaleY(1f).setDuration(320).setInterpolator(new OvershootInterpolator(3f)).start();
            return false;
        });
    }

    void refreshBar() {
        if (current == null) return;
        if (!address.hasFocus()) address.setText(HOME.equals(current.url) ? "" : current.url);
        boolean off = !blocker.enabled() || blocker.isSiteAllowed(current.url);
        String label = off ? "off" : String.valueOf(current.blocked);
        shield.setText("🛡 " + label);
        shield.setTextColor(Color.parseColor(off ? "#a1460f" : (dark() ? "#4cc283" : "#138a4b")));
        GradientDrawable sbg = new GradientDrawable();
        sbg.setCornerRadius(dp(15));
        sbg.setColor(Color.parseColor(off ? (dark() ? "#3a2a1e" : "#fbeee4") : (dark() ? "#1b3326" : "#dff3e7")));
        shield.setBackground(sbg);
        if (!off && current.blocked > lastShield && lastShield >= 0) pulse(shield);
        lastShield = current.blocked;
        String count = tabs.size() > 99 ? ":D" : String.valueOf(tabs.size());
        if (!count.contentEquals(tabCount.getText())) {
            tabCount.setText(count);
            ObjectAnimator.ofFloat(tabCount, "rotationY", 90f, 0f).setDuration(260).start();
        }
        canBack = current.web.canGoBack();
        canForward = current.web.canGoForward();
    }

    void pulse(View v) {
        v.animate().cancel();
        v.setScaleX(1.18f);
        v.setScaleY(1.18f);
        v.animate().scaleX(1f).scaleY(1f).setDuration(380).setInterpolator(new OvershootInterpolator(4f)).start();
    }

    // ================================================================== address suggestions
    static final String ICON_SEARCH = "M9.5 4H13.5L16.5 7V11L13.5 14H9.5L6.5 11V7L9.5 4M15 13 20 18";
    static final String ICON_CLOCK = "M8 3H16L21 8V16L16 21H8L3 16V8L8 3M12 7V12L15.5 14";
    static final String ICON_PAGE = "M6 3H14L19 8V21H6V3M13.5 3V8.5H19";
    static final String ICON_FILL = "M17 17 7 7M7 15V7H15";

    /** Rows under the address bar: what is typed, then matching searches and pages from history. */
    void showSuggestions(String text) {
        if (!address.hasFocus() || suggestAdapter == null) return;
        List<History.Item> list = new ArrayList<>();
        String t = text.trim();
        String typedTarget = null;
        if (addressEdited && !t.isEmpty()) {
            String target = normalize(t);
            boolean search = target.startsWith(searchUrl());
            typedTarget = search ? null : target;
            list.add(new History.Item(search, search ? t : target, "", -1, 0));
        }
        for (History.Item it : history.suggest(addressEdited ? t : "")) if (typedTarget == null || !typedTarget.equals(it.key)) list.add(it);
        if (list.isEmpty()) { hideSuggestions(); return; }
        suggestAdapter.items.clear();
        suggestAdapter.items.addAll(list);
        suggestAdapter.notifyDataSetChanged();
        suggestList.setSelectionAfterHeaderView();
        if (suggestList.getVisibility() != View.VISIBLE) {
            suggestList.setVisibility(View.VISIBLE);
            suggestList.setAlpha(0f);
            suggestList.setTranslationY(-dp(8));
            suggestList.animate().alpha(1f).translationY(0).setDuration(160).setInterpolator(new DecelerateInterpolator()).start();
        }
    }

    void hideSuggestions() { if (suggestList != null) suggestList.setVisibility(View.GONE); }

    class SuggestAdapter extends BaseAdapter {
        final List<History.Item> items = new ArrayList<>();
        @Override public int getCount() { return items.size(); }
        @Override public History.Item getItem(int i) { return i >= 0 && i < items.size() ? items.get(i) : null; }
        @Override public long getItemId(int i) { return i; }
        @Override
        public View getView(int pos, View cv, ViewGroup parent) {
            SuggestRow r;
            if (cv == null) { r = new SuggestRow(); cv = r.root; cv.setTag(r); } else r = (SuggestRow) cv.getTag();
            r.bind(items.get(pos));
            return cv;
        }
    }

    class SuggestRow {
        final LinearLayout root;
        final ImageView icon;
        final TextView title;
        final TextView sub;
        final ImageView fill;
        final int muted = c("#6b7480", "#9aa3ad");
        final PathIcon search = new PathIcon(ICON_SEARCH, muted, dp(2));
        final PathIcon clock = new PathIcon(ICON_CLOCK, muted, dp(2));
        final PathIcon page = new PathIcon(ICON_PAGE, muted, dp(2));
        History.Item item;

        SuggestRow() {
            root = new LinearLayout(MainActivity.this);
            root.setOrientation(LinearLayout.HORIZONTAL);
            root.setGravity(Gravity.CENTER_VERTICAL);
            root.setPadding(dp(18), dp(8), dp(4), dp(8));
            root.setMinimumHeight(dp(58));
            icon = new ImageView(MainActivity.this);
            icon.setScaleType(ImageView.ScaleType.CENTER);
            root.addView(icon, new LinearLayout.LayoutParams(dp(24), dp(24)));
            LinearLayout texts = new LinearLayout(MainActivity.this);
            texts.setOrientation(LinearLayout.VERTICAL);
            title = new TextView(MainActivity.this);
            title.setSingleLine(true);
            title.setEllipsize(TextUtils.TruncateAt.END);
            title.setTextSize(15.5f);
            title.setTextColor(c("#1b1f24", "#e8eaed"));
            sub = new TextView(MainActivity.this);
            sub.setSingleLine(true);
            sub.setEllipsize(TextUtils.TruncateAt.MIDDLE);
            sub.setTextSize(12.5f);
            sub.setTextColor(c("#138a4b", "#4cc283"));
            texts.addView(title);
            texts.addView(sub);
            LinearLayout.LayoutParams tl = new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1);
            tl.setMargins(dp(18), 0, dp(4), 0);
            root.addView(texts, tl);
            fill = new ImageView(MainActivity.this);
            fill.setImageDrawable(new PathIcon(ICON_FILL, muted, dp(2)));
            fill.setScaleType(ImageView.ScaleType.CENTER);
            fill.setFocusable(false);
            fill.setContentDescription("Salin ke kolom alamat");
            fill.setOnClickListener(v -> {
                if (item == null) return;
                String s = item.search ? item.key + " " : item.key;
                address.setText(s);
                address.setSelection(s.length());
            });
            springy(fill);
            root.addView(fill, new LinearLayout.LayoutParams(dp(48), dp(48)));
        }

        void bind(History.Item it) {
            item = it;
            boolean typed = it.count < 0;
            if (it.search) {
                icon.setImageDrawable(typed ? search : clock);
                title.setText(it.key);
                String engine = "Google";
                String id = prefs.getString("engine", "google");
                for (String[] e : ENGINES) if (e[0].equals(id)) engine = e[1];
                sub.setText(typed ? "Telusuri dengan " + engine : "");
                sub.setVisibility(typed ? View.VISIBLE : View.GONE);
            } else {
                icon.setImageDrawable(page);
                String t = it.title == null || it.title.isEmpty() ? History.bare(it.key) : it.title;
                title.setText(typed ? History.bare(it.key) : t);
                sub.setText(typed ? "Buka situs" : History.bare(it.key));
                sub.setVisibility(View.VISIBLE);
            }
            fill.setVisibility(typed ? View.INVISIBLE : View.VISIBLE);
        }
    }

    /** Puts the cursor in the address bar with the keyboard open (new tab, new window, home search box). */
    void focusAddress() {
        wantAddress = true;
        if (ui == null || ui.getVisibility() != View.VISIBLE) stage.postDelayed(this::doFocusAddress, 60);
    }

    void doFocusAddress() {
        if (!wantAddress) return;
        wantAddress = false;
        closeFind();
        address.requestFocus();
        address.selectAll();
        address.postDelayed(() -> {
            if (address.hasFocus()) ((InputMethodManager) getSystemService(INPUT_METHOD_SERVICE)).showSoftInput(address, 0);
        }, 80);
    }

    AlertDialog.Builder dialog() {
        return new AlertDialog.Builder(this, dark() ? android.R.style.Theme_DeviceDefault_Dialog_Alert : android.R.style.Theme_DeviceDefault_Light_Dialog_Alert);
    }

    // ================================================================== windows
    /** Opens another browser window as its own task (side by side in split screen). */
    void openWindow(String url) {
        Intent i = new Intent(this, WindowActivity.class);
        if (url != null) i.putExtra("url", url);
        i.addFlags(Intent.FLAG_ACTIVITY_NEW_DOCUMENT | Intent.FLAG_ACTIVITY_MULTIPLE_TASK | Intent.FLAG_ACTIVITY_NEW_TASK);
        if (Build.VERSION.SDK_INT >= 24) i.addFlags(Intent.FLAG_ACTIVITY_LAUNCH_ADJACENT);
        startActivity(i);
        // Many phones put the new window beside this one by themselves; only explain when they did not.
        stage.postDelayed(() -> {
            if (Build.VERSION.SDK_INT < 24 || !isInMultiWindowMode())
                Toast.makeText(getApplicationContext(), "Jendela baru dibuka. Untuk 2 layar: buka Terbaru → ikon AdFree → Layar terpisah", Toast.LENGTH_LONG).show();
        }, 1500);
    }

    // ================================================================== long press on links and images
    void onLongPress(WebView w) {
        WebView.HitTestResult r = w.getHitTestResult();
        int type = r.getType();
        if (type == WebView.HitTestResult.SRC_ANCHOR_TYPE) { linkMenu(r.getExtra(), null); return; }
        if (type == WebView.HitTestResult.IMAGE_TYPE) { linkMenu(null, r.getExtra()); return; }
        if (type == WebView.HitTestResult.SRC_IMAGE_ANCHOR_TYPE) {
            final String img = r.getExtra();
            Handler h = new Handler(Looper.getMainLooper(), msg -> {
                String href = msg.getData().getString("url");
                linkMenu(href == null || href.isEmpty() ? null : href, img);
                return true;
            });
            w.requestFocusNodeHref(h.obtainMessage());
        }
    }

    static boolean longPressable(WebView w) {
        int t = w.getHitTestResult().getType();
        return t == WebView.HitTestResult.SRC_ANCHOR_TYPE || t == WebView.HitTestResult.IMAGE_TYPE || t == WebView.HitTestResult.SRC_IMAGE_ANCHOR_TYPE;
    }

    void linkMenu(String href, String img) {
        boolean link = href != null && href.matches("(?i)^https?://.*");
        boolean image = img != null && (img.matches("(?i)^https?://.*") || img.startsWith("data:image"));
        if (!link && !image) return;
        List<String> labels = new ArrayList<>();
        List<Runnable> actions = new ArrayList<>();
        if (link) {
            labels.add("Buka di tab baru"); actions.add(() -> newTab(href, true));
            labels.add("Buka di tab latar belakang"); actions.add(() -> { newTab(href, false); toast("Dibuka di tab latar belakang"); });
            labels.add("Buka di jendela baru"); actions.add(() -> openWindow(href));
            labels.add("Salin alamat link"); actions.add(() -> copy(href));
            labels.add("Bagikan link"); actions.add(() -> startActivity(Intent.createChooser(new Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, href), "Bagikan")));
        }
        if (image && img.startsWith("http")) {
            labels.add("Buka gambar di tab baru"); actions.add(() -> newTab(img, true));
            labels.add("Unduh gambar"); actions.add(() -> download(img, mobileUa, null, null));
            labels.add("Salin alamat gambar"); actions.add(() -> copy(img));
        }
        String head = link ? History.bare(href) : History.bare(img);
        if (head.length() > 80) head = head.substring(0, 80) + "…";
        dialog().setTitle(head).setItems(labels.toArray(new String[0]), (d, which) -> actions.get(which).run()).show();
    }

    void copy(String text) {
        ((ClipboardManager) getSystemService(CLIPBOARD_SERVICE)).setPrimaryClip(ClipData.newPlainText("link", text));
        if (Build.VERSION.SDK_INT < 33) toast("Disalin");
    }

    void download(String url, String ua, String disposition, String mime) {
        try {
            String name = URLUtil.guessFileName(url, disposition, mime);
            DownloadManager.Request r = new DownloadManager.Request(Uri.parse(url));
            if (mime != null) r.setMimeType(mime);
            r.addRequestHeader("User-Agent", ua == null ? mobileUa : ua);
            String cookie = CookieManager.getInstance().getCookie(url);
            if (cookie != null) r.addRequestHeader("Cookie", cookie);
            r.setNotificationVisibility(DownloadManager.Request.VISIBILITY_VISIBLE_NOTIFY_COMPLETED);
            r.setDestinationInExternalPublicDir(Environment.DIRECTORY_DOWNLOADS, name);
            ((DownloadManager) getSystemService(Context.DOWNLOAD_SERVICE)).enqueue(r);
            toast("Mengunduh " + name);
        } catch (Exception e) {
            toast("Unduhan gagal: " + e.getMessage());
        }
    }

    /** Pins the current page to the phone's home screen; tapping it opens the page here. */
    void addToHome() {
        Tab t = current;
        if (t == null || !t.url.startsWith("http")) return;
        if (Build.VERSION.SDK_INT < 26) { toast("Butuh Android 8 atau lebih baru"); return; }
        android.content.pm.ShortcutManager sm = getSystemService(android.content.pm.ShortcutManager.class);
        if (sm == null || !sm.isRequestPinShortcutSupported()) { toast("Peluncur HP ini tidak mendukung pintasan"); return; }
        Bitmap fav = t.web.getFavicon();
        android.graphics.drawable.Icon icon;
        if (fav != null && fav.getWidth() >= 16) {
            Bitmap b = Bitmap.createBitmap(dp(48), dp(48), Bitmap.Config.ARGB_8888);
            Canvas cv = new Canvas(b);
            cv.drawColor(Color.WHITE);
            int pad = dp(10);
            cv.drawBitmap(fav, null, new android.graphics.Rect(pad, pad, dp(48) - pad, dp(48) - pad), new android.graphics.Paint(android.graphics.Paint.FILTER_BITMAP_FLAG));
            icon = android.graphics.drawable.Icon.createWithAdaptiveBitmap(Bitmap.createScaledBitmap(b, dp(108), dp(108), true));
        } else {
            icon = android.graphics.drawable.Icon.createWithResource(this, getApplicationInfo().icon);
        }
        String label = t.title == null || t.title.isEmpty() ? History.bare(t.url) : t.title;
        if (label.length() > 24) label = label.substring(0, 24);
        Intent open = new Intent(Intent.ACTION_VIEW, Uri.parse(t.url)).setClass(this, MainActivity.class);
        android.content.pm.ShortcutInfo info = new android.content.pm.ShortcutInfo.Builder(this, "page-" + Integer.toHexString(t.url.hashCode()))
            .setShortLabel(label).setIcon(icon).setIntent(open).build();
        sm.requestPinShortcut(info, null);
    }

    // ================================================================== overlay
    void openUi(String screen) {
        if (current != null && "tabs".equals(screen)) current.thumb = snapshot(current.web);
        hideKeyboard();
        ui.setVisibility(View.VISIBLE);
        ui.bringToFront();
        ui.evaluateJavascript("UI.open('" + screen + "')", null);
    }

    void hideUi() {
        ui.setVisibility(View.GONE);
        if (wantAddress) stage.postDelayed(this::doFocusAddress, 40);
    }

    String snapshot(WebView w) {
        try {
            if (w.getWidth() == 0 || w.getHeight() == 0) return null;
            float scale = 360f / w.getWidth();
            Bitmap b = Bitmap.createBitmap(360, Math.max(1, (int) (w.getHeight() * scale)), Bitmap.Config.RGB_565);
            Canvas cv = new Canvas(b);
            cv.scale(scale, scale);
            cv.translate(-w.getScrollX(), -w.getScrollY());
            w.draw(cv);
            ByteArrayOutputStream out = new ByteArrayOutputStream();
            b.compress(Bitmap.CompressFormat.JPEG, 60, out);
            b.recycle();
            return "data:image/jpeg;base64," + Base64.encodeToString(out.toByteArray(), Base64.NO_WRAP);
        } catch (Throwable e) { return null; }
    }

    // ================================================================== tabs
    Tab newTab(String url, boolean show) {
        Tab t = new Tab();
        t.web = createWebView(t);
        tabs.add(t);
        content.addView(t.web, new FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT));
        t.web.setVisibility(View.GONE);
        t.url = url;
        t.desktop = prefs.getBoolean("desktopDefault", false);
        applyUa(t, url);
        t.web.loadUrl(url);
        if (show || current == null) select(t);
        refreshBar();
        return t;
    }

    void select(Tab t) {
        if (current != null && current != t && current.web.getVisibility() == View.VISIBLE) current.thumb = snapshot(current.web);
        for (Tab x : tabs) x.web.setVisibility(x == t ? View.VISIBLE : View.GONE);
        current = t;
        lastShield = -1;
        t.web.setAlpha(0f);
        t.web.setScaleX(.96f);
        t.web.setScaleY(.96f);
        t.web.animate().alpha(1f).scaleX(1f).scaleY(1f).setDuration(260).setInterpolator(new DecelerateInterpolator()).start();
        t.web.requestFocus();
        closeFind();
        refreshBar();
    }

    void closeTab(Tab t) {
        int i = tabs.indexOf(t);
        if (i < 0) return;
        if (t.url != null && t.url.startsWith("http")) closed.push(t.url);
        tabs.remove(t);
        content.removeView(t.web);
        t.web.destroy();
        if (tabs.isEmpty()) { newTab(HOME, true); return; }
        if (current == t) select(tabs.get(Math.max(0, i - 1)));
        refreshBar();
        saveTabs();
    }

    Tab byId(int id) { for (Tab t : tabs) if (t.id == id) return t; return null; }

    // ================================================================== WebView
    WebView createWebView(Tab tab) {
        WebView w = new WebView(this);
        WebSettings s = w.getSettings();
        s.setJavaScriptEnabled(true);
        s.setDomStorageEnabled(true);
        s.setDatabaseEnabled(true);
        s.setAllowFileAccess(true);
        s.setLoadWithOverviewMode(true);
        s.setUseWideViewPort(true);
        s.setBuiltInZoomControls(true);
        s.setDisplayZoomControls(false);
        s.setSupportMultipleWindows(true);
        s.setJavaScriptCanOpenWindowsAutomatically(false);
        s.setMediaPlaybackRequiresUserGesture(false);
        s.setMixedContentMode(WebSettings.MIXED_CONTENT_COMPATIBILITY_MODE);
        // Look like Chrome for Android, not an embedded WebView.
        if (mobileUa == null) mobileUa = s.getUserAgentString().replace("; wv)", ")").replaceAll("Version/\\d+\\.\\d+ ", "");
        s.setUserAgentString(mobileUa);
        CookieManager.getInstance().setAcceptThirdPartyCookies(w, true);
        w.addJavascriptInterface(new HomeBridge(tab), "AdFreeHome");

        w.setWebViewClient(new WebViewClient() {
            @Override
            public WebResourceResponse shouldInterceptRequest(WebView view, WebResourceRequest req) {
                Uri u = req.getUrl();
                if (req.isForMainFrame() && "GET".equals(req.getMethod()) && isYouTube(u.getHost()) && youtubeOn(u.toString())) {
                    WebResourceResponse r = youtubeWithGuard(req);
                    if (r != null) return r;
                }
                if (!blocker.enabled()) return null;
                WebResourceResponse r = blocker.intercept(req, tab.url);
                if (r != null) {
                    tab.blocked++;
                    runOnUiThread(() -> { if (tab == current) refreshBar(); });
                }
                return r;
            }

            @Override
            public boolean shouldOverrideUrlLoading(WebView view, WebResourceRequest req) {
                Uri u = req.getUrl();
                String scheme = u.getScheme() == null ? "" : u.getScheme();
                if (req.isForMainFrame() && applyUa(tab, u.toString())) { view.loadUrl(u.toString()); return true; }
                if (scheme.equals("http") || scheme.equals("https") || scheme.equals("file") || scheme.equals("about") || scheme.equals("data") || scheme.equals("blob")) return false;
                try {
                    Intent i = scheme.equals("intent") ? Intent.parseUri(u.toString(), Intent.URI_INTENT_SCHEME) : new Intent(Intent.ACTION_VIEW, u);
                    i.addCategory(Intent.CATEGORY_BROWSABLE);
                    i.setComponent(null);
                    i.setSelector(null);
                    startActivity(i);
                } catch (Exception e) {
                    try {
                        String fallback = Intent.parseUri(u.toString(), Intent.URI_INTENT_SCHEME).getStringExtra("browser_fallback_url");
                        if (fallback != null && fallback.startsWith("http")) view.loadUrl(fallback);
                    } catch (Exception ignored) { }
                }
                return true;
            }

            @Override
            public void onPageStarted(WebView view, String url, Bitmap favicon) {
                if (!url.equals(tab.url)) tab.blocked = 0;
                tab.url = url;
                tab.favicon = null;
                if (isYouTube(Uri.parse(url).getHost()) && youtubeOn(url)) view.evaluateJavascript(youtubeJs, null);
                if (tab == current) { progress.setVisibility(View.VISIBLE); refreshBar(); }
            }

            @Override public void onPageCommitVisible(WebView view, String url) { injectCosmetics(view, url); }

            @Override
            public void onReceivedError(WebView view, WebResourceRequest req, android.webkit.WebResourceError err) {
                // A page that could not load (typo, no connection) is not suggested later.
                if (req.isForMainFrame()) history.remove(false, req.getUrl().toString());
            }

            @Override
            public void onPageFinished(WebView view, String url) {
                tab.url = url;
                injectCosmetics(view, url);
                if (tab == current) {
                    progress.setVisibility(View.INVISIBLE);
                    refreshBar();
                    view.postDelayed(() -> { if (tab == current) tab.thumb = snapshot(view); }, 800);
                }
                saveTabs();
                if (url.startsWith("http")) history.title(url, view.getTitle());
                String host = Uri.parse(url).getHost();
                if (host != null && (host.endsWith("google.com") || isYouTube(host))) checkAccountSoon();
            }

            @Override
            public void doUpdateVisitedHistory(WebView view, String url, boolean reload) {
                tab.url = url;
                // Recorded when the page commits (also in-page navigations such as a
                // YouTube video), so slow pages that never finish loading still count.
                if (url != null && url.startsWith("http")) {
                    // No title yet: at this moment it can still be the previous page's.
                    // onReceivedTitle / onPageFinished fill it in.
                    history.visit(url, null);
                    stage.removeCallbacks(saveHistory);
                    stage.postDelayed(saveHistory, 3000);
                }
                if (tab == current) refreshBar();
            }
        });

        w.setFindListener((active, total, done) -> { if (tab == current) findCount.setText(total == 0 ? "0/0" : (active + 1) + "/" + total); });

        w.setWebChromeClient(new WebChromeClient() {
            @Override public void onProgressChanged(WebView view, int p) { if (tab == current) progress.setProgress(p, true); }
            @Override public void onReceivedTitle(WebView view, String title) { tab.title = title; history.title(tab.url, title); }

            @Override
            public void onShowCustomView(View view, CustomViewCallback cb) {
                customView = view;
                customCallback = cb;
                fullscreen.addView(view, new FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT));
                fullscreen.setVisibility(View.VISIBLE);
                fullscreen.bringToFront();
                stage.setPadding(0, 0, 0, 0);
                getWindow().addFlags(WindowManager.LayoutParams.FLAG_FULLSCREEN);
                getWindow().getDecorView().setSystemUiVisibility(View.SYSTEM_UI_FLAG_FULLSCREEN | View.SYSTEM_UI_FLAG_HIDE_NAVIGATION | View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY);
            }

            @Override public void onHideCustomView() { exitFullscreen(); }

            @Override
            public boolean onCreateWindow(WebView view, boolean dialog, boolean userGesture, android.os.Message msg) {
                // Pop-ups without a tap are ads: refuse them. A tapped link opens a new tab.
                if (!userGesture) { tab.blocked++; refreshBar(); return false; }
                Tab t = newTab("about:blank", true);
                WebView.WebViewTransport transport = (WebView.WebViewTransport) msg.obj;
                transport.setWebView(t.web);
                msg.sendToTarget();
                return true;
            }

            @Override
            public boolean onShowFileChooser(WebView view, ValueCallback<Uri[]> cb, FileChooserParams params) {
                if (fileCallback != null) fileCallback.onReceiveValue(null);
                fileCallback = cb;
                try { startActivityForResult(params.createIntent(), PICK_FILE); } catch (ActivityNotFoundException e) { fileCallback = null; return false; }
                return true;
            }
        });

        w.setDownloadListener((url, ua, disposition, mime, length) -> download(url, ua, disposition, mime));
        // Long press on a link or image: open in new tab / window, copy, share, download.
        w.setOnLongClickListener(v -> {
            if (!longPressable(w)) return false;
            onLongPress(w);
            return true;
        });
        return w;
    }

    boolean youtubeOn(String url) { return prefs.getBoolean("youtube", true) && blocker.enabled() && !blocker.isSiteAllowed(url); }

    static boolean isYouTube(String host) { return host != null && (host.equals("youtube.com") || host.endsWith(".youtube.com")); }

    static boolean isGoogleSignIn(String url) {
        String h = url == null ? null : Uri.parse(url).getHost();
        return h != null && (h.equals("accounts.google.com") || h.equals("accounts.youtube.com"));
    }

    /**
     * Google refuses sign-in from apps built on WebView. On its sign-in pages
     * the tab presents itself as Firefox for Android. Returns true when the
     * identity changed and the load must restart with it.
     */
    boolean applyUa(Tab tab, String url) {
        WebSettings s = tab.web.getSettings();
        String want = isGoogleSignIn(url) ? FIREFOX_UA : tab.desktop ? DESKTOP_UA : mobileUa;
        if (want.equals(s.getUserAgentString())) return false;
        s.setUserAgentString(want);
        return true;
    }

    /** Puts the YouTube ad guard at the very top of <head>, before YouTube's own scripts. */
    WebResourceResponse youtubeWithGuard(WebResourceRequest req) {
        HttpURLConnection c = null;
        try {
            String url = req.getUrl().toString();
            c = (HttpURLConnection) new URL(url).openConnection();
            c.setInstanceFollowRedirects(false);
            c.setConnectTimeout(15000);
            c.setReadTimeout(20000);
            for (Map.Entry<String, String> e : req.getRequestHeaders().entrySet()) {
                if (!e.getKey().equalsIgnoreCase("Accept-Encoding")) c.setRequestProperty(e.getKey(), e.getValue());
            }
            c.setRequestProperty("User-Agent", mobileUa);
            String cookie = CookieManager.getInstance().getCookie(url);
            if (cookie != null) c.setRequestProperty("Cookie", cookie);
            int code = c.getResponseCode();
            List<String> setCookies = c.getHeaderFields().get("Set-Cookie");
            if (setCookies != null) for (String sc : setCookies) CookieManager.getInstance().setCookie(url, sc);
            String type = c.getContentType();
            if (code != 200 || type == null || !type.contains("text/html")) return null;
            ByteArrayOutputStream out = new ByteArrayOutputStream();
            try (InputStream in = c.getInputStream()) {
                byte[] buf = new byte[16384];
                int n;
                while ((n = in.read(buf)) > 0) out.write(buf, 0, n);
            }
            String html = new String(out.toByteArray(), StandardCharsets.UTF_8);
            int head = html.indexOf("<head");
            int at = head >= 0 ? html.indexOf('>', head) + 1 : 0;
            html = html.substring(0, at) + "<script>" + youtubeJs + "</script>" + html.substring(at);
            Map<String, String> headers = new HashMap<>();
            for (Map.Entry<String, List<String>> e : c.getHeaderFields().entrySet()) {
                String k = e.getKey();
                if (k == null || e.getValue() == null || e.getValue().isEmpty()) continue;
                String lk = k.toLowerCase();
                if (lk.startsWith("content-security-policy") || lk.equals("content-length") || lk.equals("content-encoding")
                    || lk.equals("transfer-encoding") || lk.equals("set-cookie") || lk.equals("content-type")) continue;
                headers.put(k, TextUtils.join(", ", e.getValue()));
            }
            return new WebResourceResponse("text/html", "utf-8", 200, "OK", headers, new ByteArrayInputStream(html.getBytes(StandardCharsets.UTF_8)));
        } catch (Exception e) {
            return null;
        } finally {
            if (c != null) c.disconnect();
        }
    }

    void injectCosmetics(WebView view, String url) {
        if (url == null || url.startsWith("file:") || !blocker.enabled() || blocker.isSiteAllowed(url)) return;
        String host = Uri.parse(url).getHost();
        // Generic rules are not used on YouTube and Google: their pages reuse class names that generic ad rules match.
        boolean google = host != null && (isYouTube(host) || host.equals("google.com") || host.endsWith(".google.com") || host.contains(".google."));
        String css = google ? "" : blocker.cosmeticCss();
        if (isYouTube(host)) css = prefs.getBoolean("youtube", true) ? ytCss : "";
        if (css.isEmpty()) return;
        String js = "(function(c){try{if(window.__afc===location.href)return;Object.defineProperty(window,'__afc',{value:location.href,writable:true,configurable:true,enumerable:false});"
            + "var s=new CSSStyleSheet();s.replaceSync(c);document.adoptedStyleSheets=document.adoptedStyleSheets.concat([s]);}catch(e){}})(" + JSONObject.quote(css) + ");";
        view.evaluateJavascript(js, null);
    }

    void exitFullscreen() {
        if (customView == null) return;
        fullscreen.removeView(customView);
        fullscreen.setVisibility(View.GONE);
        customView = null;
        getWindow().clearFlags(WindowManager.LayoutParams.FLAG_FULLSCREEN);
        getWindow().getDecorView().setSystemUiVisibility(dark() || Build.VERSION.SDK_INT < 23 ? View.SYSTEM_UI_FLAG_VISIBLE : View.SYSTEM_UI_FLAG_LIGHT_STATUS_BAR);
        stage.requestApplyInsets();
        if (customCallback != null) customCallback.onCustomViewHidden();
        customCallback = null;
    }

    // ================================================================== navigation
    String searchUrl() {
        String id = prefs.getString("engine", "google");
        for (String[] e : ENGINES) if (e[0].equals(id)) return e[2];
        return ENGINES[0][2];
    }

    String normalize(String text) {
        String s = text.trim();
        if (s.isEmpty()) return HOME;
        if (s.matches("(?i)^(https?|file|about|data):.*")) return s;
        if (!s.contains(" ") && s.matches("(?i)^[^/]+\\.[a-z]{2,}(:\\d+)?(/.*)?$")) return "https://" + s;
        return searchUrl() + Uri.encode(s);
    }

    void go(String text) {
        if (current == null) return;
        String target = normalize(text);
        applyUa(current, target);
        current.web.loadUrl(target);
        address.clearFocus();
        hideKeyboard();
        current.web.requestFocus();
    }

    void openUrl(String u) {
        for (Tab t : tabs) if (u.equals(t.url)) { select(t); return; }
        newTab(u, true);
    }

    void hideKeyboard() { ((InputMethodManager) getSystemService(INPUT_METHOD_SERVICE)).hideSoftInputFromWindow(stage.getWindowToken(), 0); }

    void toast(String s) { Toast.makeText(this, s, Toast.LENGTH_SHORT).show(); }

    void toggleSite() {
        if (current == null || current.url.startsWith("file:")) return;
        boolean off = blocker.toggleSite(current.url);
        toast(off ? "Iklan diizinkan di situs ini" : "Iklan diblokir lagi di situs ini");
        current.web.reload();
    }

    void openFind() {
        bar.setVisibility(View.INVISIBLE);
        findBar.setVisibility(View.VISIBLE);
        findBar.setTranslationY(-dp(20));
        findBar.setAlpha(0f);
        findBar.animate().translationY(0).alpha(1f).setDuration(220).setInterpolator(new OvershootInterpolator(1.5f)).start();
        findInput.setText("");
        findCount.setText("");
        findInput.requestFocus();
        ((InputMethodManager) getSystemService(INPUT_METHOD_SERVICE)).showSoftInput(findInput, 0);
    }

    void closeFind() {
        if (findBar == null || findBar.getVisibility() != View.VISIBLE) return;
        findBar.setVisibility(View.GONE);
        bar.setVisibility(View.VISIBLE);
        if (current != null) current.web.clearMatches();
        hideKeyboard();
    }

    // ================================================================== accounts
    JSONArray profiles() {
        try { return new JSONArray(prefs.getString("profiles", "[]")); } catch (Exception e) { return new JSONArray(); }
    }

    void saveProfiles(JSONArray a) { prefs.edit().putString("profiles", a.toString()).apply(); }

    JSONObject profile(String id) {
        JSONArray a = profiles();
        for (int i = 0; i < a.length(); i++) if (id.equals(a.optJSONObject(i).optString("id"))) return a.optJSONObject(i);
        return null;
    }

    String ensureProfiles() {
        JSONArray a = profiles();
        if (a.length() == 0) {
            try {
                JSONObject p = new JSONObject();
                p.put("id", "default").put("name", "Akun 1").put("email", "").put("photo", "").put("color", COLORS[0]);
                a.put(p);
                // tabs saved by the first versions belong to the first account
                String old = prefs.getString("lastTabs", "");
                prefs.edit().putString("lastTabs_default", old).apply();
            } catch (Exception ignored) { }
            saveProfiles(a);
        }
        String id = prefs.getString("currentProfile", a.optJSONObject(0).optString("id"));
        if (profile(id) == null) id = a.optJSONObject(0).optString("id");
        return id;
    }

    void updateProfile(String id, String key, String value) {
        JSONArray a = profiles();
        try {
            for (int i = 0; i < a.length(); i++) {
                JSONObject p = a.getJSONObject(i);
                if (id.equals(p.optString("id"))) p.put(key, value);
            }
        } catch (Exception ignored) { }
        saveProfiles(a);
    }

    /** Restarts the app in another account: WebView storage can only change at process start. */
    void restartInto(String id) {
        saveTabs();
        prefs.edit().putString("currentProfile", id).commit();
        startActivity(new Intent(this, RestartActivity.class).putExtra("pid", android.os.Process.myPid()).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK));
        overridePendingTransition(0, 0);
    }

    long lastAccountCheck;
    void checkAccountSoon() {
        if (System.currentTimeMillis() - lastAccountCheck < 4000) return;
        lastAccountCheck = System.currentTimeMillis();
        final String id = profileId;
        new Thread(() -> {
            try {
                Thread.sleep(1500);
                String cookie = CookieManager.getInstance().getCookie("https://accounts.google.com");
                if (cookie == null || !cookie.contains("SID")) return;
                HttpURLConnection c = (HttpURLConnection) new URL("https://accounts.google.com/ListAccounts?gpsia=1&source=ChromiumBrowser&json=standard").openConnection();
                c.setRequestMethod("POST");
                c.setDoOutput(true);
                c.setRequestProperty("Cookie", cookie);
                c.setRequestProperty("User-Agent", mobileUa);
                c.setRequestProperty("Content-Type", "application/x-www-form-urlencoded");
                c.getOutputStream().close();
                String body = AdBlocker.readAll(c.getInputStream()).replaceFirst("^\\)\\]\\}'\\s*", "");
                JSONArray list = new JSONArray(body).optJSONArray(1);
                if (list == null) return;
                for (int i = 0; i < list.length(); i++) {
                    JSONArray acc = list.optJSONArray(i);
                    if (acc == null) continue;
                    String email = acc.optString(3, "");
                    boolean valid = acc.length() <= 9 || acc.optInt(9, 1) == 1;
                    boolean signedOut = acc.length() > 14 && acc.optInt(14, 0) == 1;
                    if (!email.contains("@") || !valid || signedOut) continue;
                    String name = acc.optString(2, "");
                    String photo = acc.optString(4, "");
                    JSONObject p = profile(id);
                    if (p == null) return;
                    updateProfile(id, "email", email);
                    if (!p.optBoolean("nameLocked") && !name.isEmpty()) updateProfile(id, "name", name);
                    if (photo.startsWith("https:")) updateProfile(id, "photo", photo);
                    runOnUiThread(() -> ui.evaluateJavascript("window.UI && UI.refresh()", null));
                    return;
                }
            } catch (Exception ignored) { }
        }).start();
    }

    // ================================================================== bookmarks
    JSONArray bookmarks() {
        try { return new JSONArray(prefs.getString("bookmarks_" + profileId, "[]")); } catch (Exception e) { return new JSONArray(); }
    }

    boolean isBookmarked(String url) {
        JSONArray a = bookmarks();
        for (int i = 0; i < a.length(); i++) if (url.equals(a.optJSONObject(i).optString("url"))) return true;
        return false;
    }

    void removeBookmark(String url) {
        JSONArray a = bookmarks();
        JSONArray b = new JSONArray();
        for (int i = 0; i < a.length(); i++) if (!url.equals(a.optJSONObject(i).optString("url"))) b.put(a.optJSONObject(i));
        prefs.edit().putString("bookmarks_" + profileId, b.toString()).apply();
    }

    // ================================================================== background
    void pickBackground() {
        Intent i = new Intent(Intent.ACTION_OPEN_DOCUMENT);
        i.addCategory(Intent.CATEGORY_OPENABLE);
        i.setType("*/*");
        i.putExtra(Intent.EXTRA_MIME_TYPES, new String[] {"image/*", "video/*"});
        startActivityForResult(i, PICK_BG);
    }

    void removeMedia() {
        String f = prefs.getString("bgFile", "");
        if (!f.isEmpty()) new File(f).delete();
        prefs.edit().putString("bgFile", "").apply();
    }

    void reloadHomes() { for (Tab t : tabs) if (HOME.equals(t.url)) t.web.reload(); }

    @Override
    protected void onActivityResult(int req, int result, Intent data) {
        super.onActivityResult(req, result, data);
        if (req == PICK_FILE) {
            if (fileCallback != null) fileCallback.onReceiveValue(WebChromeClient.FileChooserParams.parseResult(result, data));
            fileCallback = null;
            return;
        }
        if (req == PICK_BG && result == RESULT_OK && data != null && data.getData() != null) {
            Uri src = data.getData();
            String mime = getContentResolver().getType(src);
            if (mime == null) mime = "image/jpeg";
            String ext = MimeTypeMap.getSingleton().getExtensionFromMimeType(mime);
            File dir = new File(getFilesDir(), "media");
            dir.mkdirs();
            File[] old = dir.listFiles();
            if (old != null) for (File f : old) f.delete();
            File dst = new File(dir, "bg-" + System.currentTimeMillis() + "." + (ext == null ? "bin" : ext));
            try (InputStream in = getContentResolver().openInputStream(src); OutputStream out = new FileOutputStream(dst)) {
                byte[] buf = new byte[65536];
                int n;
                while ((n = in.read(buf)) > 0) out.write(buf, 0, n);
                prefs.edit().putString("bgFile", dst.getAbsolutePath()).putString("bgType", mime.startsWith("video") ? "video" : "image").apply();
                toast("Latar beranda diganti");
                reloadHomes();
                ui.evaluateJavascript("window.UI && UI.refresh()", null);
            } catch (Exception e) {
                toast("Gagal: " + e.getMessage());
            }
        }
    }

    String bgType() {
        String file = prefs.getString("bgFile", "");
        if (!file.isEmpty() && new File(file).exists()) return prefs.getString("bgType", "image");
        return prefs.getString("bgGradient", "0").isEmpty() ? "none" : "gradient";
    }

    int gradient() {
        String g = prefs.getString("bgGradient", "0");
        try { return g.isEmpty() ? 0 : Integer.parseInt(g); } catch (Exception e) { return 0; }
    }

    // ================================================================== bridge for ui.html
    class UiBridge {
        void ui(Runnable r) { runOnUiThread(r); }

        @JavascriptInterface public void hide() { ui(MainActivity.this::hideUi); }

        @JavascriptInterface
        public String menuState() {
            try {
                Tab t = current;
                boolean web = t != null && t.url != null && t.url.startsWith("http");
                JSONObject p = profile(profileId);
                return new JSONObject()
                    .put("canBack", canBack).put("canForward", canForward).put("web", web)
                    .put("bookmarked", web && isBookmarked(t.url)).put("desktop", t != null && t.desktop)
                    .put("siteOff", web && blocker.isSiteAllowed(t.url)).put("blocked", t == null ? 0 : t.blocked)
                    .put("canReopen", !closed.isEmpty()).put("window", isWindow()).put("windowNumber", windowNumber)
                    .put("account", p == null ? "" : p.optString("name") + (p.optString("email").isEmpty() ? "" : " · " + p.optString("email")))
                    .toString();
            } catch (Exception e) { return "{}"; }
        }

        @JavascriptInterface public void back() { ui(() -> { if (current != null && current.web.canGoBack()) current.web.goBack(); }); }
        @JavascriptInterface public void forward() { ui(() -> { if (current != null && current.web.canGoForward()) current.web.goForward(); }); }
        @JavascriptInterface public void reload() { ui(() -> { if (current != null) current.web.reload(); }); }
        @JavascriptInterface public void newTab() { ui(() -> { MainActivity.this.newTab(HOME, true); focusAddress(); }); }
        @JavascriptInterface public void newWindow() { ui(() -> openWindow(null)); }
        @JavascriptInterface public void closeWindow() { ui(() -> { if (isWindow()) finishAndRemoveTask(); }); }
        @JavascriptInterface public void copyLink() { ui(() -> { if (current != null && current.url.startsWith("http")) copy(current.url); }); }
        @JavascriptInterface public void addToHome() { ui(MainActivity.this::addToHome); }

        @JavascriptInterface
        public String history() {
            JSONArray a = new JSONArray();
            try {
                for (History.Item it : MainActivity.this.history.all()) {
                    a.put(new JSONObject().put("search", it.search).put("key", it.key).put("title", it.title == null ? "" : it.title)
                        .put("host", it.search ? "" : History.bare(it.key)).put("count", it.count).put("last", it.last));
                }
            } catch (Exception ignored) { }
            return a.toString();
        }

        @JavascriptInterface public void removeHistory(boolean search, String key) { MainActivity.this.history.remove(search, key); }
        @JavascriptInterface public void clearHistory() { MainActivity.this.history.clear(); }
        @JavascriptInterface public void reopenTab() { ui(() -> { if (!closed.isEmpty()) MainActivity.this.newTab(closed.pop(), true); }); }
        @JavascriptInterface public void find() { ui(MainActivity.this::openFind); }
        @JavascriptInterface public void toggleSite() { ui(MainActivity.this::toggleSite); }
        @JavascriptInterface public void open(String url) { ui(() -> openUrl(url)); }
        @JavascriptInterface public void openText(String text) { ui(() -> openUrl(normalize(text))); }

        @JavascriptInterface
        public void downloads() {
            ui(() -> { try { startActivity(new Intent(DownloadManager.ACTION_VIEW_DOWNLOADS)); } catch (Exception e) { toast("Tidak ada aplikasi unduhan"); } });
        }

        @JavascriptInterface
        public void share() {
            ui(() -> {
                if (current == null || !current.url.startsWith("http")) return;
                Intent i = new Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, current.url);
                startActivity(Intent.createChooser(i, "Bagikan"));
            });
        }

        @JavascriptInterface
        public void toggleDesktop() {
            ui(() -> {
                if (current == null) return;
                current.desktop = !current.desktop;
                applyUa(current, current.url);
                current.web.reload();
            });
        }

        @JavascriptInterface
        public String toggleBookmark() {
            Tab t = current;
            if (t == null || !t.url.startsWith("http")) return "false";
            if (isBookmarked(t.url)) { removeBookmark(t.url); return "false"; }
            try {
                JSONArray a = MainActivity.this.bookmarks();
                a.put(new JSONObject().put("title", t.title).put("url", t.url));
                prefs.edit().putString("bookmarks_" + profileId, a.toString()).apply();
            } catch (Exception ignored) { }
            return "true";
        }

        @JavascriptInterface public String bookmarks() { return MainActivity.this.bookmarks().toString(); }
        @JavascriptInterface public void removeBookmark(String url) { MainActivity.this.removeBookmark(url); }

        @JavascriptInterface
        public String tabs() {
            JSONArray a = new JSONArray();
            try {
                for (Tab t : new ArrayList<>(MainActivity.this.tabs)) {
                    String host = t.url == null ? "" : Uri.parse(t.url).getHost();
                    a.put(new JSONObject().put("id", t.id).put("title", HOME.equals(t.url) ? "Tab baru" : t.title).put("url", t.url)
                        .put("host", host == null ? "" : host.replaceFirst("^www\\.", "")).put("thumb", t.thumb == null ? "" : t.thumb)
                        .put("active", t == current).put("home", HOME.equals(t.url)));
                }
            } catch (Exception ignored) { }
            return a.toString();
        }

        @JavascriptInterface public void selectTab(int id) { ui(() -> { Tab t = byId(id); if (t != null) select(t); }); }
        @JavascriptInterface public void closeTab(int id) { ui(() -> { Tab t = byId(id); if (t != null) MainActivity.this.closeTab(t); }); }

        @JavascriptInterface
        public void closeAll() {
            ui(() -> {
                for (Tab t : new ArrayList<>(MainActivity.this.tabs)) {
                    if (t.url != null && t.url.startsWith("http")) closed.push(t.url);
                    MainActivity.this.tabs.remove(t);
                    content.removeView(t.web);
                    t.web.destroy();
                }
                current = null;
                MainActivity.this.newTab(HOME, true);
            });
        }

        // ---- settings
        @JavascriptInterface
        public String settings() {
            try {
                JSONObject p = profile(profileId);
                JSONArray engines = new JSONArray();
                for (String[] e : ENGINES) engines.put(new JSONObject().put("id", e[0]).put("name", e[1]));
                JSONArray allow = new JSONArray();
                for (String d : blocker.allowlist()) allow.put(d);
                String version = "";
                try { version = getPackageManager().getPackageInfo(getPackageName(), 0).versionName; } catch (Exception ignored) { }
                return new JSONObject()
                    .put("account", p == null ? "" : p.optString("name")).put("email", p == null ? "" : p.optString("email"))
                    .put("blockAds", blocker.enabled()).put("youtube", prefs.getBoolean("youtube", true))
                    .put("total", blocker.total).put("domains", blocker.domains()).put("allowlist", allow)
                    .put("bgType", bgType()).put("gradient", gradient()).put("dim", prefs.getInt("bgDim", 25))
                    .put("desktopDefault", prefs.getBoolean("desktopDefault", false))
                    .put("engines", engines).put("engine", prefs.getString("engine", "google")).put("version", version)
                    .toString();
            } catch (Exception e) { return "{}"; }
        }

        @JavascriptInterface
        public void setOption(String key, String value) {
            boolean on = "true".equals(value);
            if ("blockAds".equals(key) || "youtube".equals(key) || "desktopDefault".equals(key)) prefs.edit().putBoolean(key, on).apply();
            ui(() -> { refreshBar(); if (!"desktopDefault".equals(key) && current != null && current.url.startsWith("http")) current.web.reload(); });
        }

        @JavascriptInterface public void setEngine(String id) { prefs.edit().putString("engine", id).apply(); ui(MainActivity.this::reloadHomes); }
        @JavascriptInterface public void removeAllowed(String d) { blocker.removeAllowed(d); }
        @JavascriptInterface public void pickBackground() { ui(MainActivity.this::pickBackground); }

        @JavascriptInterface
        public void setGradient(int g) {
            removeMedia();
            prefs.edit().putString("bgGradient", String.valueOf(g)).apply();
            ui(MainActivity.this::reloadHomes);
        }

        @JavascriptInterface public void setDim(int d) { prefs.edit().putInt("bgDim", Math.max(0, Math.min(90, d))).apply(); }

        @JavascriptInterface
        public void updateFilters() {
            new Thread(() -> {
                boolean ok = blocker.refresh();
                runOnUiThread(() -> ui.evaluateJavascript("UI.toast(" + JSONObject.quote(ok ? "Daftar filter terbaru: " + blocker.domains() + " domain" : "Gagal memperbarui, coba lagi nanti") + ");UI.refresh()", null));
            }).start();
        }

        @JavascriptInterface
        public void clearData() {
            ui(() -> {
                CookieManager.getInstance().removeAllCookies(null);
                WebStorage.getInstance().deleteAllData();
                for (Tab t : MainActivity.this.tabs) { t.web.clearCache(true); t.web.clearHistory(); }
                updateProfile(profileId, "email", "");
                updateProfile(profileId, "photo", "");
            });
        }

        // ---- accounts
        @JavascriptInterface
        public String accounts() {
            try {
                JSONObject p = profile(profileId);
                return new JSONObject().put("list", profiles()).put("current", profileId).put("currentEmail", p == null ? "" : p.optString("email")).toString();
            } catch (Exception e) { return "{}"; }
        }

        @JavascriptInterface public void switchAccount(String id) { ui(() -> { if (profile(id) != null) restartInto(id); }); }

        @JavascriptInterface
        public void addAccount() {
            JSONArray a = profiles();
            try {
                String id = Long.toString(System.currentTimeMillis(), 36);
                a.put(new JSONObject().put("id", id).put("name", "Akun " + (a.length() + 1)).put("email", "").put("photo", "")
                    .put("color", COLORS[a.length() % COLORS.length]));
                saveProfiles(a);
                prefs.edit().putBoolean("signInOnStart", true).commit();
                ui(() -> restartInto(id));
            } catch (Exception ignored) { }
        }

        @JavascriptInterface
        public void signIn() {
            ui(() -> {
                JSONObject p = profile(profileId);
                MainActivity.this.newTab(p != null && !p.optString("email").isEmpty() ? ADD_LOGIN_URL : LOGIN_URL, true);
            });
        }

        @JavascriptInterface
        public void renameAccount(String id, String name) {
            updateProfile(id, "name", name);
            JSONArray a = profiles();
            try { for (int i = 0; i < a.length(); i++) if (id.equals(a.getJSONObject(i).optString("id"))) a.getJSONObject(i).put("nameLocked", true); } catch (Exception ignored) { }
            saveProfiles(a);
        }

        @JavascriptInterface
        public void deleteAccount(String id) {
            if (id.equals(profileId)) return;
            JSONArray a = profiles();
            JSONArray b = new JSONArray();
            for (int i = 0; i < a.length(); i++) if (!id.equals(a.optJSONObject(i).optString("id"))) b.put(a.optJSONObject(i));
            saveProfiles(b);
            prefs.edit().remove("lastTabs_" + id).remove("bookmarks_" + id).apply();
            deleteTree(new File(getApplicationInfo().dataDir, "app_webview_p_" + id));
            deleteTree(new File(getCacheDir(), "WebView_p_" + id));
        }
    }

    static void deleteTree(File f) {
        if (f == null || !f.exists()) return;
        File[] kids = f.listFiles();
        if (kids != null) for (File k : kids) deleteTree(k);
        f.delete();
    }

    /** API for the new tab page only (file:///android_asset/home.html). */
    class HomeBridge {
        final Tab tab;
        HomeBridge(Tab tab) { this.tab = tab; }
        boolean ok() { return tab.url != null && tab.url.startsWith(HOME); }

        @JavascriptInterface
        public String state() {
            if (!ok()) return "{}";
            try {
                String file = prefs.getString("bgFile", "");
                JSONObject p = profile(profileId);
                JSONObject o = new JSONObject();
                o.put("bgType", bgType());
                o.put("bgUrl", file.isEmpty() ? "" : Uri.fromFile(new File(file)).toString());
                o.put("gradient", gradient());
                o.put("dim", prefs.getInt("bgDim", 25));
                o.put("total", blocker.total);
                o.put("name", p == null ? "" : p.optString("name"));
                o.put("shortcuts", new JSONArray(prefs.getString("shortcuts",
                    "[{\"title\":\"YouTube\",\"url\":\"https://m.youtube.com/\"},{\"title\":\"Google\",\"url\":\"https://www.google.com/\"},{\"title\":\"Gmail\",\"url\":\"https://mail.google.com/\"}]")));
                String id = prefs.getString("engine", "google");
                for (String[] e : ENGINES) if (e[0].equals(id)) o.put("engine", e[1]);
                return o.toString();
            } catch (Exception e) { return "{}"; }
        }

        @JavascriptInterface public void pickBackground() { if (ok()) runOnUiThread(MainActivity.this::pickBackground); }
        @JavascriptInterface public void setDim(int dim) { if (ok()) prefs.edit().putInt("bgDim", Math.max(0, Math.min(90, dim))).apply(); }
        @JavascriptInterface public void setGradient(int g) { if (ok()) { removeMedia(); prefs.edit().putString("bgGradient", String.valueOf(g)).apply(); } }
        @JavascriptInterface public void plain() { if (ok()) { removeMedia(); prefs.edit().putString("bgGradient", "").apply(); } }

        @JavascriptInterface
        public void saveShortcuts(String json) {
            if (!ok()) return;
            try { new JSONArray(json); prefs.edit().putString("shortcuts", json).apply(); } catch (Exception ignored) { }
        }

        @JavascriptInterface public void go(String text) { if (ok()) runOnUiThread(() -> MainActivity.this.go(text)); }

        /** The search box on the new tab page opens the real address bar (with suggestions). */
        @JavascriptInterface public void focusAddress() { if (ok()) runOnUiThread(() -> { if (tab == current) MainActivity.this.focusAddress(); }); }
    }

    // ================================================================== lifecycle
    void saveTabs() {
        if (isWindow()) return;
        StringBuilder sb = new StringBuilder();
        for (Tab t : tabs) if (t.url != null && t.url.startsWith("http")) sb.append(t.url).append('\n');
        prefs.edit().putString("lastTabs_" + profileId, sb.toString()).apply();
    }

    @Override protected void onPause() { super.onPause(); saveTabs(); blocker.save(); history.save(); CookieManager.getInstance().flush(); }

    @Override
    protected void onDestroy() {
        for (Tab t : new ArrayList<>(tabs)) { content.removeView(t.web); t.web.destroy(); }
        tabs.clear();
        super.onDestroy();
    }

    @Override
    protected void onNewIntent(Intent intent) {
        super.onNewIntent(intent);
        String u = urlFromIntent(intent);
        if (u != null) openUrl(u);
    }

    String urlFromIntent(Intent i) {
        if (i == null) return null;
        // Only web links: other apps must not open local files in this browser.
        if (Intent.ACTION_VIEW.equals(i.getAction()) && i.getData() != null) {
            String scheme = i.getData().getScheme();
            return "http".equals(scheme) || "https".equals(scheme) ? i.getDataString() : null;
        }
        if (Intent.ACTION_SEND.equals(i.getAction())) {
            String t = i.getStringExtra(Intent.EXTRA_TEXT);
            if (t != null) return normalize(t);
        }
        return null;
    }

    @Override
    public void onBackPressed() {
        if (ui.getVisibility() == View.VISIBLE) {
            ui.evaluateJavascript("UI.back()", r -> { if (!"true".equals(r)) hideUi(); });
            return;
        }
        if (customView != null) { exitFullscreen(); return; }
        if (findBar.getVisibility() == View.VISIBLE) { closeFind(); return; }
        if (address.hasFocus()) { address.clearFocus(); current.web.requestFocus(); return; }
        if (current != null && current.web.canGoBack()) { current.web.goBack(); return; }
        if (tabs.size() > 1) { closeTab(current); return; }
        super.onBackPressed();
    }
}
