package local.adfree.browser;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.os.Process;

/**
 * Runs in its own process (":restart"). Ends the browser process, then starts
 * the browser again, which picks up the newly chosen account's storage
 * (WebView storage can only be chosen when a process starts).
 */
public class RestartActivity extends Activity {
    @Override
    protected void onCreate(Bundle state) {
        super.onCreate(state);
        int pid = getIntent().getIntExtra("pid", -1);
        if (pid > 0) Process.killProcess(pid);
        startActivity(new Intent(this, MainActivity.class).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TASK));
        finish();
        overridePendingTransition(0, 0);
        Process.killProcess(Process.myPid());
    }
}
