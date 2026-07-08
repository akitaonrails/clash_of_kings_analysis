package com.hcg.cok.fcm;

import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.Intent;
import android.graphics.BitmapFactory;
import android.media.RingtoneManager;
import android.os.Build;
import android.os.Bundle;
import android.util.Log;
import androidx.core.app.NotificationCompat;
import androidx.core.internal.view.SupportMenu;
import androidx.core.os.BuildCompat;
import com.amazonaws.mobileconnectors.s3.transferutility.TransferService;
import com.google.firebase.messaging.FirebaseMessagingService;
import com.google.firebase.messaging.RemoteMessage;
import java.io.IOException;
import java.net.URL;
import java.util.Map;
import net.sobot.SobotHelper$$ExternalSyntheticApiModelOutline0;
import org.hcg.IF.IF;
import org.hcg.IF.R;
import org.hcg.IF.SDKConfig;

/* JADX INFO: loaded from: classes5.dex */
public class MyMessagingService extends FirebaseMessagingService {
    static final /* synthetic */ boolean $assertionsDisabled = false;
    private static final String CHANNEL_DESC = "CLASH OF KINGS";
    private static final String CHANNEL_NAME = "Clash Of Kings";
    public static final String FCM_PARAM = "picture";
    private int numMessages = 0;
    RemoteMessage.Notification notificationCache = null;
    private String tmpFrom = "";
    private String TAG = "COK_FCM";

    @Override // com.google.firebase.messaging.FirebaseMessagingService
    public void onMessageReceived(RemoteMessage remoteMessage) {
        super.onMessageReceived(remoteMessage);
        this.notificationCache = remoteMessage.getNotification();
        Map<String, String> data = remoteMessage.getData();
        Log.d(this.TAG, "onMessageReceived :" + remoteMessage.getFrom());
        this.tmpFrom = remoteMessage.getFrom();
        sendNotification(this.notificationCache, data);
    }

    private void sendNotification(RemoteMessage.Notification notification, Map<String, String> map) {
        String body;
        String title;
        Bundle bundle = new Bundle();
        bundle.putString("picture", map.get("picture"));
        Intent intent = new Intent(this, (Class<?>) IF.class);
        intent.putExtras(bundle);
        NotificationManager notificationManager = (NotificationManager) getSystemService(TransferService.INTENT_KEY_NOTIFICATION);
        if (Build.VERSION.SDK_INT >= 26) {
            NotificationChannel notificationChannelM = SobotHelper$$ExternalSyntheticApiModelOutline0.m("default", CHANNEL_NAME, 3);
            notificationChannelM.setDescription(CHANNEL_DESC);
            notificationChannelM.setShowBadge(true);
            notificationChannelM.canShowBadge();
            notificationChannelM.enableLights(true);
            notificationChannelM.setLightColor(SupportMenu.CATEGORY_MASK);
            notificationChannelM.enableVibration(true);
            notificationChannelM.setVibrationPattern(new long[]{100, 200, 300, 400, 500});
            notificationManager.createNotificationChannel(notificationChannelM);
        }
        PendingIntent activity = PendingIntent.getActivity(this, 0, intent, BuildCompat.isAtLeastS() ? 201326592 : 134217728);
        if (notification == null) {
            body = "";
            title = body;
        } else {
            title = notification.getTitle();
            body = notification.getBody();
        }
        if (title == null || title == "") {
            title = SDKConfig.FB_APP_NAME;
        }
        if (body == null || body == "") {
            if (this.tmpFrom != "") {
                body = "Your kingdom is changing!";
            } else {
                body = "Your kingdom is changing~";
            }
        }
        Log.d(this.TAG, "title:" + title + ", body:" + body);
        NotificationCompat.Builder priority = new NotificationCompat.Builder(this, "default").setSmallIcon(R.drawable.notification_icon).setLargeIcon(BitmapFactory.decodeResource(getResources(), R.drawable.notification_large_icon)).setContentTitle(title).setContentText(body).setAutoCancel(true).setSound(RingtoneManager.getDefaultUri(2)).setContentIntent(activity).setContentInfo(SDKConfig.FB_APP_NAME).setLights(SupportMenu.CATEGORY_MASK, 1000, 300).setDefaults(6).setPriority(4);
        int i = this.numMessages + 1;
        this.numMessages = i;
        NotificationCompat.Builder number = priority.setNumber(i);
        try {
            String str = map.get("picture");
            if (str != null && !"".equals(str)) {
                number.setStyle(new NotificationCompat.BigPictureStyle().bigPicture(BitmapFactory.decodeStream(new URL(str).openConnection().getInputStream())).setSummaryText(body));
            }
        } catch (IOException e) {
            e.printStackTrace();
        }
        notificationManager.notify(this.numMessages, number.build());
    }
}
