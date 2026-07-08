package com.clash.of.kings;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.util.Log;
import com.google.android.apps.analytics.MyAnalyticsReceiver;
import com.google.android.gms.analytics.CampaignTrackingReceiver;
import org.cocos2dx.ext.Tracker;
import org.hcg.stac.empire.core.util.DebugLog;

/* JADX INFO: loaded from: classes.dex */
public class COKInstallReceiver extends BroadcastReceiver {
    @Override // android.content.BroadcastReceiver
    public void onReceive(Context context, Intent intent) {
        Log.d(DebugLog.GAME_TAG, "cok install receiver");
        try {
            Log.d(DebugLog.GAME_TAG, "receiver by google begin");
            new CampaignTrackingReceiver().onReceive(context, intent);
            Log.d(DebugLog.GAME_TAG, "receiver by google end");
        } catch (Exception e) {
            Tracker.reportException(context, e);
        }
        new MyAnalyticsReceiver().onReceive(context, intent);
    }
}
