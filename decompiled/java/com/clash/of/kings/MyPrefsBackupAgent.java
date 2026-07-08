package com.clash.of.kings;

import android.app.backup.BackupAgentHelper;
import android.app.backup.SharedPreferencesBackupHelper;
import android.util.Log;

/* JADX INFO: loaded from: classes.dex */
public class MyPrefsBackupAgent extends BackupAgentHelper {
    static final String PREFS = "user_preferences_new";
    static final String PREFS_BACKUP_KEY = "prefs";

    @Override // android.app.backup.BackupAgent
    public void onCreate() {
        Log.d("MyPrefsBackupAgent start", "MyPrefsBackupAgent start");
        addHelper(PREFS_BACKUP_KEY, new SharedPreferencesBackupHelper(this, "user_preferences_new"));
    }
}
