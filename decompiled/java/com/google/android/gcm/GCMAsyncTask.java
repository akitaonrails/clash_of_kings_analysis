package com.google.android.gcm;

import android.app.Activity;
import android.os.AsyncTask;
import android.text.TextUtils;
import android.util.Log;
import org.hcg.IF.IF;
import org.hcg.notifies.AmazonNotificationManager;
import org.hcg.stac.empire.core.util.DebugLog;

/* JADX INFO: loaded from: classes3.dex */
public class GCMAsyncTask extends AsyncTask<Activity, Void, Void> {
    /* JADX INFO: Access modifiers changed from: protected */
    @Override // android.os.AsyncTask
    public Void doInBackground(Activity... activityArr) {
        try {
            IF r1 = IF.getInstance();
            GCMIntentService.safeSetSenderId(GCMBaseIntentService.GCM_DEFAULT_SENDER_ID);
            GCMRegistrar.checkDevice(r1);
            String registrationId = GCMRegistrar.getRegistrationId(r1);
            if (TextUtils.isEmpty(registrationId)) {
                Log.d(DebugLog.GAME_TAG, "COK MultiNotification GCMAsyncTask waiting for Parse register");
            } else {
                Log.d(DebugLog.GAME_TAG, "COK MultiNotification GCMAsyncTask already has regId " + registrationId);
                AmazonNotificationManager.doWhenRegisteredGCM(registrationId);
            }
            return null;
        } catch (UnsupportedOperationException e) {
            Log.e("CommonActivity", e.getMessage());
            return null;
        } catch (Exception e2) {
            Log.e("CommonActivity", e2.getMessage());
            return null;
        }
    }
}
