package com.parse;

import android.content.Context;
import android.os.PowerManager;

/* JADX INFO: loaded from: classes5.dex */
class ParseWakeLock {
    private static final String TAG = "com.parse.ParseWakeLock";
    private static volatile boolean hasWakeLockPermission = true;
    private final PowerManager.WakeLock wakeLock;

    public static ParseWakeLock acquireNewWakeLock(Context context, int i, String str, long j) {
        PowerManager.WakeLock wakeLock = null;
        if (hasWakeLockPermission) {
            try {
                PowerManager powerManager = (PowerManager) context.getApplicationContext().getSystemService("power");
                if (powerManager != null) {
                    PowerManager.WakeLock wakeLockNewWakeLock = powerManager.newWakeLock(i, str);
                    if (wakeLockNewWakeLock != null) {
                        wakeLockNewWakeLock.setReferenceCounted(false);
                        if (j == 0) {
                            wakeLockNewWakeLock.acquire();
                        } else {
                            wakeLockNewWakeLock.acquire(j);
                        }
                    }
                    wakeLock = wakeLockNewWakeLock;
                }
            } catch (SecurityException unused) {
                PLog.e(TAG, "Failed to acquire a PowerManager.WakeLock. This isnecessary for reliable handling of pushes. Please add this to your Manifest.xml: <uses-permission android:name=\"android.permission.WAKE_LOCK\" /> ");
                hasWakeLockPermission = false;
            }
        }
        return new ParseWakeLock(wakeLock);
    }

    private ParseWakeLock(PowerManager.WakeLock wakeLock) {
        this.wakeLock = wakeLock;
    }

    public void release() {
        PowerManager.WakeLock wakeLock = this.wakeLock;
        if (wakeLock != null) {
            wakeLock.release();
        }
    }
}
