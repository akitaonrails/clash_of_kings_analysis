package com.parse;

import android.app.AlarmManager;
import android.app.PendingIntent;
import android.content.BroadcastReceiver;
import android.content.ComponentName;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.os.Bundle;
import android.os.SystemClock;
import bolts.Continuation;
import bolts.Task;
import com.google.android.gcm.GCMConstants;
import java.io.File;
import java.io.IOException;
import java.util.ArrayList;
import java.util.Random;
import java.util.concurrent.Callable;
import java.util.concurrent.atomic.AtomicInteger;

/* JADX INFO: loaded from: classes5.dex */
class GcmRegistrar {
    private static final String ERROR_EXTRA = "error";
    private static final String FILENAME_DEVICE_TOKEN_LAST_MODIFIED = "deviceTokenLastModified";
    private static final String PARSE_SENDER_ID = "1076345567071";
    public static final String REGISTER_ACTION = "com.google.android.c2dm.intent.REGISTER";
    private static final String REGISTRATION_ID_EXTRA = "registration_id";
    private static final String SENDER_ID_EXTRA = "com.parse.push.gcm_sender_id";
    private static final String TAG = "com.parse.GcmRegistrar";
    private Context context;
    private long localDeviceTokenLastModified;
    private final Object localDeviceTokenLastModifiedMutex = new Object();
    private final Object lock = new Object();
    private Request request = null;

    public static GcmRegistrar getInstance() {
        return Singleton.INSTANCE;
    }

    private static class Singleton {
        public static final GcmRegistrar INSTANCE = new GcmRegistrar(Parse.getApplicationContext());

        private Singleton() {
        }
    }

    private static String actualSenderIDFromExtra(Object obj) {
        if (!(obj instanceof String)) {
            return null;
        }
        String str = (String) obj;
        if (str.startsWith("id:")) {
            return str.substring(3);
        }
        return null;
    }

    GcmRegistrar(Context context) {
        this.context = context;
    }

    public Task<Void> registerAsync() {
        Task taskOnSuccessTask;
        if (ManifestInfo.getPushType() != PushType.GCM) {
            return Task.forResult(null);
        }
        synchronized (this.lock) {
            final ParseInstallation currentInstallation = ParseInstallation.getCurrentInstallation();
            taskOnSuccessTask = (currentInstallation.getDeviceToken() == null ? Task.forResult(true) : isLocalDeviceTokenStaleAsync()).onSuccessTask(new Continuation<Boolean, Task<Void>>() { // from class: com.parse.GcmRegistrar.1
                /* JADX WARN: Can't rename method to resolve collision */
                @Override // bolts.Continuation
                public Task<Void> then(Task<Boolean> task) throws Exception {
                    if (!task.getResult().booleanValue()) {
                        return Task.forResult(null);
                    }
                    if (currentInstallation.getPushType() != PushType.GCM) {
                        currentInstallation.setPushType(PushType.GCM);
                    }
                    GcmRegistrar.this.sendRegistrationRequestAsync();
                    return Task.forResult(null);
                }
            });
        }
        return taskOnSuccessTask;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public Task<Void> sendRegistrationRequestAsync() {
        Object obj;
        synchronized (this.lock) {
            if (this.request != null) {
                return Task.forResult(null);
            }
            Bundle applicationMetadata = ManifestInfo.getApplicationMetadata(this.context);
            String str = PARSE_SENDER_ID;
            if (applicationMetadata != null && (obj = applicationMetadata.get(SENDER_ID_EXTRA)) != null) {
                String strActualSenderIDFromExtra = actualSenderIDFromExtra(obj);
                if (strActualSenderIDFromExtra != null) {
                    str = "1076345567071," + strActualSenderIDFromExtra;
                } else {
                    PLog.e(TAG, "Found com.parse.push.gcm_sender_id <meta-data> element with value \"" + obj.toString() + "\", but the value is missing the expected \"id:\" prefix.");
                }
            }
            Request requestCreateAndSend = Request.createAndSend(this.context, str);
            this.request = requestCreateAndSend;
            return requestCreateAndSend.getTask().continueWith(new Continuation<String, Void>() { // from class: com.parse.GcmRegistrar.2
                @Override // bolts.Continuation
                public Void then(Task<String> task) {
                    Exception error = task.getError();
                    if (error != null) {
                        PLog.e(GcmRegistrar.TAG, "Got error when trying to register for GCM push", error);
                    }
                    synchronized (GcmRegistrar.this.lock) {
                        GcmRegistrar.this.request = null;
                    }
                    return null;
                }
            });
        }
    }

    public Task<Void> handleRegistrationIntentAsync(Intent intent) {
        ArrayList arrayList = new ArrayList();
        String stringExtra = intent.getStringExtra("registration_id");
        if (stringExtra != null && stringExtra.length() > 0) {
            ParseInstallation currentInstallation = ParseInstallation.getCurrentInstallation();
            if (!stringExtra.equals(currentInstallation.getDeviceToken())) {
                currentInstallation.setPushType(PushType.GCM);
                currentInstallation.setDeviceToken(stringExtra);
                arrayList.add(currentInstallation.saveInBackground());
            }
            arrayList.add(updateLocalDeviceTokenLastModifiedAsync());
        }
        synchronized (this.lock) {
            Request request = this.request;
            if (request != null) {
                request.onReceiveResponseIntent(intent);
            }
        }
        return Task.whenAll(arrayList);
    }

    int getRequestIdentifier() {
        int i;
        synchronized (this.lock) {
            Request request = this.request;
            i = request != null ? request.identifier : 0;
        }
        return i;
    }

    Task<Boolean> isLocalDeviceTokenStaleAsync() {
        return getLocalDeviceTokenLastModifiedAsync().onSuccessTask(new Continuation<Long, Task<Boolean>>() { // from class: com.parse.GcmRegistrar.3
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<Boolean> then(Task<Long> task) throws Exception {
                return Task.forResult(Boolean.valueOf(task.getResult().longValue() != ManifestInfo.getLastModified()));
            }
        });
    }

    Task<Void> updateLocalDeviceTokenLastModifiedAsync() {
        return Task.call(new Callable<Void>() { // from class: com.parse.GcmRegistrar.4
            @Override // java.util.concurrent.Callable
            public Void call() throws Exception {
                synchronized (GcmRegistrar.this.localDeviceTokenLastModifiedMutex) {
                    GcmRegistrar.this.localDeviceTokenLastModified = ManifestInfo.getLastModified();
                    try {
                        ParseFileUtils.writeStringToFile(GcmRegistrar.getLocalDeviceTokenLastModifiedFile(), String.valueOf(GcmRegistrar.this.localDeviceTokenLastModified), "UTF-8");
                    } catch (IOException unused) {
                    }
                }
                return null;
            }
        }, Task.BACKGROUND_EXECUTOR);
    }

    private Task<Long> getLocalDeviceTokenLastModifiedAsync() {
        return Task.call(new Callable<Long>() { // from class: com.parse.GcmRegistrar.5
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // java.util.concurrent.Callable
            public Long call() throws Exception {
                Long lValueOf;
                synchronized (GcmRegistrar.this.localDeviceTokenLastModifiedMutex) {
                    if (GcmRegistrar.this.localDeviceTokenLastModified != 0) {
                        lValueOf = Long.valueOf(GcmRegistrar.this.localDeviceTokenLastModified);
                    } else {
                        try {
                            String fileToString = ParseFileUtils.readFileToString(GcmRegistrar.getLocalDeviceTokenLastModifiedFile(), "UTF-8");
                            GcmRegistrar.this.localDeviceTokenLastModified = Long.valueOf(fileToString).longValue();
                        } catch (IOException unused) {
                            GcmRegistrar.this.localDeviceTokenLastModified = 0L;
                        }
                        lValueOf = Long.valueOf(GcmRegistrar.this.localDeviceTokenLastModified);
                    }
                }
                return lValueOf;
            }
        }, Task.BACKGROUND_EXECUTOR);
    }

    static File getLocalDeviceTokenLastModifiedFile() {
        return new File(Parse.getParseCacheDir("GCMRegistrar"), FILENAME_DEVICE_TOKEN_LAST_MODIFIED);
    }

    static void deleteLocalDeviceTokenLastModifiedFile() {
        ParseFileUtils.deleteQuietly(getLocalDeviceTokenLastModifiedFile());
    }

    private static class Request {
        private static final int BACKOFF_INTERVAL_MS = 3000;
        private static final int MAX_RETRIES = 5;
        private static final String RETRY_ACTION = "com.parse.RetryGcmRegistration";
        private final PendingIntent appIntent;
        private final Context context;
        private final int identifier;
        private final Random random;
        private final PendingIntent retryIntent;
        private final BroadcastReceiver retryReceiver;
        private final String senderId;
        private final Task<String>.TaskCompletionSource tcs;
        private final AtomicInteger tries;

        public static Request createAndSend(Context context, String str) {
            Request request = new Request(context, str);
            request.send();
            return request;
        }

        private Request(Context context, String str) {
            this.context = context;
            this.senderId = str;
            Random random = new Random();
            this.random = random;
            int iNextInt = random.nextInt();
            this.identifier = iNextInt;
            this.tcs = Task.create();
            this.appIntent = PendingIntent.getBroadcast(context, iNextInt, new Intent(), 0);
            this.tries = new AtomicInteger(0);
            String packageName = context.getPackageName();
            Intent intent = new Intent(RETRY_ACTION).setPackage(packageName);
            intent.addCategory(packageName);
            intent.putExtra("random", iNextInt);
            this.retryIntent = PendingIntent.getBroadcast(context, iNextInt, intent, 0);
            BroadcastReceiver broadcastReceiver = new BroadcastReceiver() { // from class: com.parse.GcmRegistrar.Request.1
                @Override // android.content.BroadcastReceiver
                public void onReceive(Context context2, Intent intent2) {
                    if (intent2 == null || intent2.getIntExtra("random", 0) != Request.this.identifier) {
                        return;
                    }
                    Request.this.send();
                }
            };
            this.retryReceiver = broadcastReceiver;
            IntentFilter intentFilter = new IntentFilter();
            intentFilter.addAction(RETRY_ACTION);
            intentFilter.addCategory(packageName);
            context.registerReceiver(broadcastReceiver, intentFilter);
        }

        public Task<String> getTask() {
            return this.tcs.getTask();
        }

        /* JADX INFO: Access modifiers changed from: private */
        public void send() {
            ComponentName componentNameStartService;
            Intent intent = new Intent("com.google.android.c2dm.intent.REGISTER");
            intent.setPackage("com.google.android.gsf");
            intent.putExtra(GCMConstants.EXTRA_SENDER, this.senderId);
            intent.putExtra(GCMConstants.EXTRA_APPLICATION_PENDING_INTENT, this.appIntent);
            try {
                componentNameStartService = this.context.startService(intent);
            } catch (SecurityException unused) {
                componentNameStartService = null;
            }
            if (componentNameStartService == null) {
                finish(null, "GSF_PACKAGE_NOT_AVAILABLE");
            }
            this.tries.incrementAndGet();
            PLog.v(GcmRegistrar.TAG, "Sending GCM registration intent");
        }

        public void onReceiveResponseIntent(Intent intent) {
            String stringExtra = intent.getStringExtra("registration_id");
            String stringExtra2 = intent.getStringExtra("error");
            if (stringExtra == null && stringExtra2 == null) {
                PLog.e(GcmRegistrar.TAG, "Got no registration info in GCM onReceiveResponseIntent");
                return;
            }
            if ("SERVICE_NOT_AVAILABLE".equals(stringExtra2) && this.tries.get() < 5) {
                ((AlarmManager) this.context.getSystemService(androidx.core.app.NotificationCompat.CATEGORY_ALARM)).set(2, SystemClock.elapsedRealtime() + ((long) (((1 << this.tries.get()) * 3000) + this.random.nextInt(3000))), this.retryIntent);
                return;
            }
            finish(stringExtra, stringExtra2);
        }

        private void finish(String str, String str2) {
            boolean zTrySetError;
            if (str != null) {
                zTrySetError = this.tcs.trySetResult(str);
            } else {
                zTrySetError = this.tcs.trySetError(new Exception("GCM registration error: " + str2));
            }
            if (zTrySetError) {
                this.appIntent.cancel();
                this.retryIntent.cancel();
                this.context.unregisterReceiver(this.retryReceiver);
            }
        }
    }
}
