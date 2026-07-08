package com.appcoins.sdk.billing;

import android.content.ComponentName;
import android.os.IBinder;
import com.appcoins.sdk.billing.listeners.AppCoinsBillingStateListener;

/* JADX INFO: loaded from: classes.dex */
public interface ConnectionLifeCycle {
    void onConnect(ComponentName name, IBinder service, final AppCoinsBillingStateListener listener);

    void onDisconnect(final AppCoinsBillingStateListener listener);
}
