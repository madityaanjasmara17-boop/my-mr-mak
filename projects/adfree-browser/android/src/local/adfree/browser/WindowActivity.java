package local.adfree.browser;

/**
 * A second (third, ...) browser window. Each one is its own task, so Android
 * shows it as a separate app in Recents and two can run side by side in split
 * screen or as pop-up windows. Shares the account, bookmarks, history and ad
 * blocker with the main window, but keeps its own tabs.
 */
public class WindowActivity extends MainActivity {
    @Override boolean isWindow() { return true; }
}
