package org.hcg.notifies;

import android.app.IntentService;
import android.content.Context;
import android.content.Intent;
import android.util.Log;
import com.google.android.gms.drive.DriveFile;
import org.hcg.stac.empire.core.util.DebugLog;
import org.hcg.util.CommonUtil;

/* JADX INFO: loaded from: classes7.dex */
public class LocalNotificationIntentService extends IntentService {
    public LocalNotificationIntentService() {
        super("org.hcg.notifies.LocalNotificationIntentService");
    }

    @Override // android.app.IntentService
    public final void onHandleIntent(Intent intent) {
        if (intent == null) {
            return;
        }
        LocalNotificationManager.wasNotificationSelected = true;
        LocalNotificationManager.selectedNotificationCode = intent.getStringExtra(LocalNotificationManager.NOTIFICATION_CODE_KEY);
        LocalNotificationManager.selectedNotificationData = intent.getByteArrayExtra(LocalNotificationManager.ACTION_DATA_KEY);
        Context applicationContext = getApplicationContext();
        if (intent.getExtras() != null && (intent.getExtras().getString(LocalNotificationManager.PUSH_CLICK_DATA) != null || intent.getExtras().containsKey(LocalNotificationManager.PUSH_CLICK_DATA_TYPE))) {
            LocalNotificationManager localNotificationManager = new LocalNotificationManager(applicationContext);
            if (intent.getExtras().getString(LocalNotificationManager.PUSH_CLICK_DATA) != null) {
                localNotificationManager.setPushClickData(intent.getExtras().getString(LocalNotificationManager.PUSH_CLICK_DATA));
            }
            if (intent.getExtras().containsKey(LocalNotificationManager.PUSH_CLICK_DATA_TYPE)) {
                localNotificationManager.setPushClickDataType(intent.getExtras().getInt(LocalNotificationManager.PUSH_CLICK_DATA_TYPE));
            }
        }
        if (!CommonUtil.isAppInForeground()) {
            Log.d(DebugLog.GAME_TAG, "COK LocalNotificationIntentService::onHandleIntent App is running in foreground");
            Intent launchIntentForPackage = getBaseContext().getPackageManager().getLaunchIntentForPackage(getBaseContext().getPackageName());
            launchIntentForPackage.addFlags(DriveFile.MODE_READ_ONLY);
            launchIntentForPackage.setAction("android.intent.action.MAIN");
            launchIntentForPackage.addCategory("android.intent.category.LAUNCHER");
            launchIntentForPackage.putExtra("pushType", "testpush");
            applicationContext.startActivity(launchIntentForPackage);
        } else {
            Log.d(DebugLog.GAME_TAG, "COK LocalNotificationIntentService::onHandleIntent App is running in background");
        }
        Log.d("LocalIntentService", "onHandleIntent：Intent: " + intent.toString());
    }
}
