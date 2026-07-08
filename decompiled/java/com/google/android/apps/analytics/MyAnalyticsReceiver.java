package com.google.android.apps.analytics;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.util.Log;
import org.cocos2dx.ext.Tracker;

/* JADX INFO: loaded from: classes3.dex */
public class MyAnalyticsReceiver extends BroadcastReceiver {
    public static final String AD_INFO = "AdReferrerStore";
    public static final String AD_REF = "referrer";
    static final String INSTALL_ACTION = "com.android.vending.INSTALL_REFERRER";
    private static final String REFERRER_KEY = "referrer";

    @Override // android.content.BroadcastReceiver
    public void onReceive(Context context, Intent intent) {
        Log.d("COK MyAnalyticsReceiver", "onReceive context=" + context);
        try {
            saveAdRefferToLocal(context, intent);
        } catch (Exception e) {
            Tracker.reportException(context, e);
        }
    }

    private void saveAdRefferToLocal(Context context, Intent intent) throws Exception {
        if (!INSTALL_ACTION.equals(intent.getAction())) {
            throw new Exception("wrong intent " + intent.getAction());
        }
        String stringExtra = intent.getStringExtra("referrer");
        if (!INSTALL_ACTION.equals(intent.getAction()) || stringExtra == null) {
            return;
        }
        saveAdReferrer(context, stringExtra);
    }

    private static void saveAdReferrer(Context context, String str) {
        SharedPreferences.Editor editorEdit = context.getSharedPreferences(AD_INFO, 0).edit();
        editorEdit.putString("referrer", str);
        editorEdit.commit();
    }

    public static String getAdReferrer(Context context) {
        return context.getSharedPreferences(AD_INFO, 0).getString("referrer", null);
    }
}
