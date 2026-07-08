package org.hcg.notifies;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.net.ConnectivityManager;
import android.net.NetworkInfo;
import android.util.Log;
import org.cocos2dx.ext.Native;
import org.hcg.IF.IF;

/* JADX INFO: loaded from: classes7.dex */
public class NetworkChangeReceiver extends BroadcastReceiver {
    @Override // android.content.BroadcastReceiver
    public void onReceive(Context context, Intent intent) {
        Log.d("NetworkChangeState", "NetworkChangeReceiver triggered 111!!");
        if (!isOnline(context) || IF.getInstance() == null) {
            return;
        }
        IF.getInstance().runOnGLThread(new Runnable() { // from class: org.hcg.notifies.NetworkChangeReceiver.1
            @Override // java.lang.Runnable
            public void run() {
                if (IF.getInstance() != null) {
                    Native.networkAvailable(true);
                }
            }
        });
    }

    public boolean isOnline(Context context) {
        Log.d("NetworkChangeState", "NetworkChangeReceiver triggered 222!!");
        NetworkInfo activeNetworkInfo = ((ConnectivityManager) context.getSystemService("connectivity")).getActiveNetworkInfo();
        return activeNetworkInfo != null && activeNetworkInfo.isConnected();
    }
}
