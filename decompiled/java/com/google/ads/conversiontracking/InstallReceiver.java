package com.google.ads.conversiontracking;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.net.Uri;
import android.util.Log;
import com.google.android.apps.analytics.MyAnalyticsReceiver;

/* JADX INFO: loaded from: classes3.dex */
public class InstallReceiver extends BroadcastReceiver {
    @Override // android.content.BroadcastReceiver
    public void onReceive(Context context, Intent intent) {
        String stringExtra = intent.getStringExtra(MyAnalyticsReceiver.AD_REF);
        if (!"com.android.vending.INSTALL_REFERRER".equals(intent.getAction()) || stringExtra == null) {
            return;
        }
        String strValueOf = String.valueOf(stringExtra);
        Log.i("GoogleConversionReporter", strValueOf.length() != 0 ? "Received install referrer: ".concat(strValueOf) : new String("Received install referrer: "));
        AdWordsConversionReporter.registerReferrer(context, Uri.parse("http://hostname/").buildUpon().appendQueryParameter(MyAnalyticsReceiver.AD_REF, stringExtra).build());
    }
}
