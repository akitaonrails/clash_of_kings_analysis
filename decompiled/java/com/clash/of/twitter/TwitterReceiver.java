package com.clash.of.twitter;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.util.Log;
import com.clash.of.share.ShareManager;

/* JADX INFO: loaded from: classes.dex */
public class TwitterReceiver extends BroadcastReceiver {
    private static final String TAG = "TwitterReceiver";

    @Override // android.content.BroadcastReceiver
    public void onReceive(Context context, Intent intent) {
        Log.d(TAG, "onReceive");
        ShareManager.getTwitterShare().notifyShareResult(context, intent);
    }
}
