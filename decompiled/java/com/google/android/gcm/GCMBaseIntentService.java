package com.google.android.gcm;

import android.app.AlarmManager;
import android.app.IntentService;
import android.app.PendingIntent;
import android.content.Context;
import android.content.Intent;
import android.os.PowerManager;
import android.os.SystemClock;
import android.util.Log;
import androidx.core.app.NotificationCompat;
import androidx.core.os.BuildCompat;
import com.facebook.AuthenticationTokenClaims;
import java.util.Random;
import java.util.concurrent.TimeUnit;

/* JADX INFO: loaded from: classes3.dex */
public abstract class GCMBaseIntentService extends IntentService {
    private static final String EXTRA_TOKEN = "token";
    public static final String GCM_DEFAULT_SENDER_ID = "1076345567071,312229299745";
    public static final String GCM_PREFERENCE = "gcm_preference";
    public static final String GCM_SERVICE_PACKAGE_PATH = "com.google.android.gcm";
    private static final Object LOCK = GCMBaseIntentService.class;
    private static final int MAX_BACKOFF_MS;
    public static final String TAG = "GCMBaseIntentService";
    private static final String TOKEN;
    private static final String WAKELOCK_KEY = "cok:GCM_LIB";
    private static int sCounter;
    private static final Random sRandom;
    private static PowerManager.WakeLock sWakeLock;
    private final String[] mSenderIds;

    protected void onDeletedMessages(Context context, int i) {
    }

    protected abstract void onError(Context context, String str);

    protected abstract void onMessage(Context context, Intent intent);

    protected boolean onRecoverableError(Context context, String str) {
        return true;
    }

    protected abstract void onRegistered(Context context, String str);

    protected abstract void onUnregistered(Context context, String str);

    static {
        Random random = new Random();
        sRandom = random;
        MAX_BACKOFF_MS = (int) TimeUnit.SECONDS.toMillis(3600L);
        TOKEN = Long.toBinaryString(random.nextLong());
    }

    protected GCMBaseIntentService() {
        this(getName("DynamicSenderIds"), null);
    }

    protected GCMBaseIntentService(String... strArr) {
        this(getName(strArr), strArr);
    }

    private GCMBaseIntentService(String str, String[] strArr) {
        super(str);
        this.mSenderIds = strArr;
    }

    private static String getName(String str) {
        StringBuilder sb = new StringBuilder("GCMIntentService-");
        sb.append(str);
        sb.append("-");
        int i = sCounter + 1;
        sCounter = i;
        sb.append(i);
        String string = sb.toString();
        Log.v(TAG, "Intent service name: " + string);
        return string;
    }

    private static String getName(String[] strArr) {
        return getName(GCMRegistrar.getFlatSenderIds(strArr));
    }

    protected String[] getSenderIds(Context context) {
        String[] strArr = this.mSenderIds;
        if (strArr != null) {
            return strArr;
        }
        throw new IllegalStateException("sender id not set on constructor");
    }

    @Override // android.app.IntentService
    public final void onHandleIntent(Intent intent) {
        try {
            Context applicationContext = getApplicationContext();
            String action = intent.getAction();
            Log.v(TAG, "onHandleIntent action:" + action);
            if ("com.google.android.c2dm.intent.REGISTRATION".equals(action)) {
                GCMRegistrar.setRetryBroadcastReceiver(applicationContext);
                handleRegistration(applicationContext, intent);
            } else if ("com.google.android.c2dm.intent.RECEIVE".equals(action)) {
                String stringExtra = intent.getStringExtra("message_type");
                if (stringExtra == null) {
                    onMessage(applicationContext, intent);
                } else if (stringExtra.equals("deleted_messages")) {
                    String stringExtra2 = intent.getStringExtra(GCMConstants.EXTRA_TOTAL_DELETED);
                    if (stringExtra2 != null) {
                        try {
                            int i = Integer.parseInt(stringExtra2);
                            Log.v(TAG, "Received deleted messages notification: " + i);
                            onDeletedMessages(applicationContext, i);
                        } catch (NumberFormatException unused) {
                            Log.e(TAG, "GCM returned invalid number of deleted messages: " + stringExtra2);
                        }
                    }
                } else {
                    Log.e(TAG, "Received unknown special message: " + stringExtra);
                }
            } else if (GCMConstants.INTENT_FROM_GCM_LIBRARY_RETRY.equals(action)) {
                String stringExtra3 = intent.getStringExtra("token");
                if (!TOKEN.equals(stringExtra3)) {
                    Log.e(TAG, "Received invalid token: " + stringExtra3);
                    synchronized (LOCK) {
                        PowerManager.WakeLock wakeLock = sWakeLock;
                        if (wakeLock == null || !wakeLock.isHeld()) {
                            Log.e(TAG, "Wakelock reference is null");
                        } else {
                            Log.v(TAG, "Releasing wakelock");
                            sWakeLock.release();
                        }
                    }
                    return;
                }
                if (GCMRegistrar.isRegistered(applicationContext)) {
                    GCMRegistrar.internalUnregister(applicationContext);
                } else {
                    GCMRegistrar.internalRegister(applicationContext, getSenderIds(applicationContext));
                }
            }
            synchronized (LOCK) {
                PowerManager.WakeLock wakeLock2 = sWakeLock;
                if (wakeLock2 == null || !wakeLock2.isHeld()) {
                    Log.e(TAG, "Wakelock reference is null");
                } else {
                    Log.v(TAG, "Releasing wakelock");
                    sWakeLock.release();
                }
            }
        } catch (Throwable th) {
            synchronized (LOCK) {
                PowerManager.WakeLock wakeLock3 = sWakeLock;
                if (wakeLock3 == null || !wakeLock3.isHeld()) {
                    Log.e(TAG, "Wakelock reference is null");
                } else {
                    Log.v(TAG, "Releasing wakelock");
                    sWakeLock.release();
                }
                throw th;
            }
        }
    }

    static void runIntentInService(Context context, Intent intent, String str) {
        synchronized (LOCK) {
            if (sWakeLock == null) {
                sWakeLock = ((PowerManager) context.getSystemService("power")).newWakeLock(1, WAKELOCK_KEY);
            }
        }
        Log.v(TAG, "Acquiring wakelock");
        sWakeLock.acquire(AuthenticationTokenClaims.MAX_TIME_SINCE_TOKEN_ISSUED);
        GCMIntentService.safeSetSenderId(GCM_DEFAULT_SENDER_ID);
        intent.setClassName(context, str);
        try {
            context.startService(intent);
        } catch (Exception unused) {
        }
    }

    private void handleRegistration(Context context, Intent intent) {
        String stringExtra = intent.getStringExtra(GCMConstants.EXTRA_REGISTRATION_ID);
        String stringExtra2 = intent.getStringExtra("error");
        String stringExtra3 = intent.getStringExtra(GCMConstants.EXTRA_UNREGISTERED);
        Log.d(TAG, "handleRegistration: registrationId = " + stringExtra + ", error = " + stringExtra2 + ", unregistered = " + stringExtra3);
        if (stringExtra != null) {
            GCMRegistrar.resetBackoff(context);
            GCMRegistrar.setRegistrationId(context, stringExtra);
            onRegistered(context, stringExtra);
            return;
        }
        if (stringExtra3 != null) {
            GCMRegistrar.resetBackoff(context);
            onUnregistered(context, GCMRegistrar.clearRegistrationId(context));
            return;
        }
        Log.d(TAG, "Registration error: " + stringExtra2);
        if ("SERVICE_NOT_AVAILABLE".equals(stringExtra2)) {
            if (onRecoverableError(context, stringExtra2)) {
                int backoff = GCMRegistrar.getBackoff(context);
                int iNextInt = (backoff / 2) + sRandom.nextInt(backoff);
                Log.d(TAG, "Scheduling registration retry, backoff = " + iNextInt + " (" + backoff + ")");
                Intent intent2 = new Intent(GCMConstants.INTENT_FROM_GCM_LIBRARY_RETRY);
                intent2.putExtra("token", TOKEN);
                ((AlarmManager) context.getSystemService(NotificationCompat.CATEGORY_ALARM)).set(3, SystemClock.elapsedRealtime() + ((long) iNextInt), PendingIntent.getBroadcast(context, 0, intent2, BuildCompat.isAtLeastS() ? 67108864 : 0));
                if (backoff < MAX_BACKOFF_MS) {
                    GCMRegistrar.setBackoff(context, backoff * 2);
                    return;
                }
                return;
            }
            Log.d(TAG, "Not retrying failed operation");
            return;
        }
        onError(context, stringExtra2);
    }
}
