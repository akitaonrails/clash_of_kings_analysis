package org.hcg.notifies;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.util.Log;
import org.hcg.util.CommonUtil;

/* JADX INFO: loaded from: classes7.dex */
public class LocalBroadcastReceiver extends BroadcastReceiver {
    @Override // android.content.BroadcastReceiver
    public void onReceive(Context context, Intent intent) {
        if (CommonUtil.isAppInForeground()) {
            Log.d("LocalBroadcastReceiver", "onReceive：App is running in foreground");
            return;
        }
        Log.d("LocalBroadcastReceiver", "onReceive：App is not running");
        try {
            new LocalNotificationManager(context).fireNotificationNew(context, intent);
        } catch (Throwable th) {
            th.printStackTrace();
        }
        Log.d("LocalBroadcastReceiver", "onReceive：Local notification Intent: " + intent.toString());
    }
}
