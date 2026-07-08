package com.parse;

import android.app.Notification;
import android.app.NotificationManager;
import android.content.Context;
import com.amazonaws.mobileconnectors.s3.transferutility.TransferService;
import java.util.concurrent.atomic.AtomicInteger;

/* JADX INFO: loaded from: classes5.dex */
class ParseNotificationManager {
    public static final String TAG = "com.parse.ParseNotificationManager";
    private final AtomicInteger notificationCount = new AtomicInteger(0);
    private volatile boolean shouldShowNotifications = true;

    ParseNotificationManager() {
    }

    public static class Singleton {
        private static final ParseNotificationManager INSTANCE = new ParseNotificationManager();
    }

    public static ParseNotificationManager getInstance() {
        return Singleton.INSTANCE;
    }

    public void setShouldShowNotifications(boolean z) {
        this.shouldShowNotifications = z;
    }

    public int getNotificationCount() {
        return this.notificationCount.get();
    }

    public void showNotification(Context context, Notification notification) {
        if (context == null || notification == null) {
            return;
        }
        this.notificationCount.incrementAndGet();
        if (this.shouldShowNotifications) {
            NotificationManager notificationManager = (NotificationManager) context.getSystemService(TransferService.INTENT_KEY_NOTIFICATION);
            int iCurrentTimeMillis = (int) System.currentTimeMillis();
            try {
                notificationManager.notify(iCurrentTimeMillis, notification);
            } catch (SecurityException unused) {
                notification.defaults = 5;
                notificationManager.notify(iCurrentTimeMillis, notification);
            }
        }
    }
}
