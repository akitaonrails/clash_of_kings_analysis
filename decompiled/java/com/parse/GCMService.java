package com.parse;

import android.app.Service;
import android.content.Intent;
import android.os.IBinder;
import java.lang.ref.WeakReference;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import org.jboss.netty.handler.codec.rtsp.RtspHeaders;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes5.dex */
class GCMService implements ProxyService {
    public static final String RECEIVE_PUSH_ACTION = "com.google.android.c2dm.intent.RECEIVE";
    public static final String REGISTER_RESPONSE_ACTION = "com.google.android.c2dm.intent.REGISTRATION";
    private static final String TAG = "GCMService";
    private ExecutorService executor;
    private final WeakReference<Service> parent;

    @Override // com.parse.ProxyService
    public IBinder onBind(Intent intent) {
        return null;
    }

    GCMService(Service service) {
        this.parent = new WeakReference<>(service);
    }

    @Override // com.parse.ProxyService
    public void onCreate() {
        this.executor = Executors.newSingleThreadExecutor();
    }

    @Override // com.parse.ProxyService
    public void onDestroy() {
        ExecutorService executorService = this.executor;
        if (executorService != null) {
            executorService.shutdown();
            this.executor = null;
        }
    }

    @Override // com.parse.ProxyService
    public int onStartCommand(final Intent intent, int i, final int i2) {
        this.executor.execute(new Runnable() { // from class: com.parse.GCMService.1
            @Override // java.lang.Runnable
            public void run() {
                try {
                    GCMService.this.onHandleIntent(intent);
                } finally {
                    ServiceUtils.completeWakefulIntent(intent);
                    GCMService.this.stopParent(i2);
                }
            }
        });
        return 2;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onHandleIntent(Intent intent) {
        if (intent != null) {
            String action = intent.getAction();
            if ("com.google.android.c2dm.intent.REGISTRATION".equals(action)) {
                handleGcmRegistrationIntent(intent);
            } else {
                if ("com.google.android.c2dm.intent.RECEIVE".equals(action)) {
                    handleGcmPushIntent(intent);
                    return;
                }
                PLog.e(TAG, "PushService got unknown intent in GCM mode: " + intent);
            }
        }
    }

    private void handleGcmRegistrationIntent(Intent intent) {
        try {
            GcmRegistrar.getInstance().handleRegistrationIntentAsync(intent).waitForCompletion();
        } catch (InterruptedException unused) {
        }
    }

    private void handleGcmPushIntent(Intent intent) {
        JSONObject jSONObject;
        String stringExtra = intent.getStringExtra("message_type");
        if (stringExtra != null) {
            PLog.i(TAG, "Ignored special message type " + stringExtra + " from GCM via intent " + intent);
            return;
        }
        String stringExtra2 = intent.getStringExtra("push_id");
        String stringExtra3 = intent.getStringExtra(RtspHeaders.Values.TIME);
        String stringExtra4 = intent.getStringExtra("data");
        String stringExtra5 = intent.getStringExtra("channel");
        if (stringExtra4 != null) {
            try {
                jSONObject = new JSONObject(stringExtra4);
            } catch (JSONException e) {
                PLog.e(TAG, "Ignoring push because of JSON exception while processing: " + stringExtra4, e);
                return;
            }
        } else {
            jSONObject = null;
        }
        PushRouter.getInstance().handlePush(stringExtra2, stringExtra3, stringExtra5, jSONObject);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void stopParent(int i) {
        Service service = this.parent.get();
        if (service != null) {
            service.stopSelf(i);
        }
    }
}
