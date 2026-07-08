package org.hcg.notifies;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.util.Log;
import org.hcg.util.CommonUtil;

/* JADX INFO: loaded from: classes7.dex */
public class NotificationReceiver extends BroadcastReceiver {
    @Override // android.content.BroadcastReceiver
    public void onReceive(Context context, Intent intent) {
        Log.d("NotificationReceiver", "onReceive：Local notification Intent: " + intent.toString());
        if (CommonUtil.isAppInForeground()) {
            return;
        }
        try {
            new LocalNotificationManager(context).fireNotificationNew(context, intent);
        } catch (Throwable th) {
            th.printStackTrace();
        }
    }
}
