package com.elex.chatservice.view.danmu;

import android.app.Activity;
import android.app.Service;
import android.content.Context;
import android.content.Intent;
import android.os.Binder;
import android.os.IBinder;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.controller.DanmuManager;

/* JADX INFO: loaded from: classes3.dex */
public class DanmuService extends Service {
    private static final String TAG = "DanmuService";
    Context context;
    private DanmuBinder danmuBinder = new DanmuBinder();

    public class DanmuBinder extends Binder {
        public DanmuBinder() {
        }

        public DanmuService getService() {
            return DanmuService.this;
        }
    }

    public void showDanmu(Activity activity) {
        DanmuManager.getInstance().createDanmuWindow(activity);
    }

    @Override // android.app.Service
    public IBinder onBind(Intent intent) {
        SDKLog.d(TAG, "onBind");
        return this.danmuBinder;
    }

    @Override // android.app.Service
    public boolean onUnbind(Intent intent) {
        SDKLog.d(TAG, "onUnbind");
        return super.onUnbind(intent);
    }

    @Override // android.app.Service
    public void onCreate() {
        super.onCreate();
        this.context = this;
        SDKLog.d(TAG, "onCreate");
    }

    @Override // android.app.Service
    public int onStartCommand(Intent intent, int i, int i2) {
        return super.onStartCommand(intent, 1, i2);
    }

    @Override // android.app.Service
    public void onStart(Intent intent, int i) {
        super.onStart(intent, i);
    }

    @Override // android.app.Service
    public void onDestroy() {
        super.onDestroy();
    }
}
