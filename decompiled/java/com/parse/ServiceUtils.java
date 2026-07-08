package com.parse;

import android.app.Service;
import android.content.Context;
import android.content.Intent;
import android.util.SparseArray;

/* JADX INFO: loaded from: classes5.dex */
final class ServiceUtils {
    private static final String TAG = "com.parse.ServiceUtils";
    private static final String WAKE_LOCK_EXTRA = "parseWakeLockId";
    private static final SparseArray<ParseWakeLock> wakeLocks = new SparseArray<>();
    private static int wakeLockId = 0;

    ServiceUtils() {
    }

    public static boolean runIntentInService(Context context, Intent intent, Class<? extends Service> cls) {
        if (intent != null) {
            if (cls != null) {
                intent.setClass(context, cls);
            }
            z = context.startService(intent) != null;
            if (!z) {
                PLog.e(TAG, "Could not start the service. Make sure that the XML tag <service android:name=\"" + cls + "\" /> is in your AndroidManifest.xml as a child of the <application> element.");
            }
        }
        return z;
    }

    public static boolean runWakefulIntentInService(Context context, Intent intent, Class<? extends Service> cls) {
        if (intent == null) {
            return false;
        }
        ParseWakeLock parseWakeLockAcquireNewWakeLock = ParseWakeLock.acquireNewWakeLock(context, 1, intent.toString(), 0L);
        SparseArray<ParseWakeLock> sparseArray = wakeLocks;
        synchronized (sparseArray) {
            intent.putExtra(WAKE_LOCK_EXTRA, wakeLockId);
            sparseArray.append(wakeLockId, parseWakeLockAcquireNewWakeLock);
            wakeLockId++;
        }
        boolean zRunIntentInService = runIntentInService(context, intent, cls);
        if (zRunIntentInService) {
            return zRunIntentInService;
        }
        completeWakefulIntent(intent);
        return zRunIntentInService;
    }

    public static void completeWakefulIntent(Intent intent) {
        ParseWakeLock parseWakeLock;
        if (intent == null || !intent.hasExtra(WAKE_LOCK_EXTRA)) {
            return;
        }
        int intExtra = intent.getIntExtra(WAKE_LOCK_EXTRA, -1);
        SparseArray<ParseWakeLock> sparseArray = wakeLocks;
        synchronized (sparseArray) {
            parseWakeLock = sparseArray.get(intExtra);
            sparseArray.remove(intExtra);
        }
        if (parseWakeLock == null) {
            PLog.e(TAG, "Got wake lock id of " + intExtra + " in intent, but no such lock found in global map. Was completeWakefulIntent called twice for the same intent?");
            return;
        }
        parseWakeLock.release();
    }
}
