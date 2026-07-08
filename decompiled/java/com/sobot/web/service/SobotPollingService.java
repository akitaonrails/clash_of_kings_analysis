package com.sobot.web.service;

import android.app.Service;
import android.content.Intent;
import android.os.Handler;
import android.os.IBinder;
import android.os.Looper;
import com.sobot.web.SobotWebApi;
import com.sobot.web.model.StringResultCallBack;
import com.sobot.web.utils.ZhiChiConstant;

/* JADX INFO: loaded from: classes5.dex */
public class SobotPollingService extends Service {
    private static final long POLLING_INTERVAL = 300000;
    private Handler handler;
    private String partnerId;
    private Runnable pollingTask;

    @Override // android.app.Service
    public IBinder onBind(Intent intent) {
        return null;
    }

    @Override // android.app.Service
    public void onCreate() {
        super.onCreate();
        this.handler = new Handler(Looper.getMainLooper());
    }

    @Override // android.app.Service
    public int onStartCommand(Intent intent, int i, int i2) {
        if (intent != null) {
            this.partnerId = intent.getStringExtra("partnerId");
        }
        startPolling();
        return 1;
    }

    private void startPolling() {
        stopPolling();
        Runnable runnable = new Runnable() { // from class: com.sobot.web.service.SobotPollingService.1
            @Override // java.lang.Runnable
            public void run() {
                if (SobotPollingService.this.partnerId != null) {
                    SobotWebApi.getUnreadMessageCount(SobotPollingService.this.getApplicationContext(), SobotPollingService.this.partnerId, new StringResultCallBack<Integer>() { // from class: com.sobot.web.service.SobotPollingService.1.1
                        @Override // com.sobot.web.model.StringResultCallBack
                        public void onSuccess(Integer num) {
                            SobotPollingService.this.sendBroadcast(SobotPollingService.this.createResultIntent("success", num, null));
                        }

                        @Override // com.sobot.web.model.StringResultCallBack
                        public void onFailure(Exception exc, String str) {
                            SobotPollingService.this.sendBroadcast(SobotPollingService.this.createResultIntent("failure", null, str));
                        }
                    });
                }
                SobotPollingService.this.handler.postDelayed(this, 300000L);
            }
        };
        this.pollingTask = runnable;
        this.handler.post(runnable);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public Intent createResultIntent(String str, Integer num, String str2) {
        Intent intent = new Intent(ZhiChiConstant.SOBOT_ACTION_UNREAD_COUNT);
        intent.putExtra("status", str);
        if (num != null) {
            intent.putExtra("unreadCount", num);
        }
        if (str2 != null) {
            intent.putExtra("error", str2);
        }
        return intent;
    }

    private void stopPolling() {
        Runnable runnable;
        Handler handler = this.handler;
        if (handler == null || (runnable = this.pollingTask) == null) {
            return;
        }
        handler.removeCallbacks(runnable);
    }

    @Override // android.app.Service
    public void onDestroy() {
        super.onDestroy();
        stopPolling();
    }
}
