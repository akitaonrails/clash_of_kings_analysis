package com.parse;

import android.app.Activity;
import android.app.Notification;
import android.app.PendingIntent;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.graphics.Bitmap;
import android.net.Uri;
import android.os.Bundle;
import com.facebook.share.internal.ShareConstants;
import com.parse.NotificationCompat;
import java.util.Locale;
import java.util.Random;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes5.dex */
public class ParsePushBroadcastReceiver extends BroadcastReceiver {
    public static final String ACTION_PUSH_DELETE = "com.parse.push.intent.DELETE";
    public static final String ACTION_PUSH_OPEN = "com.parse.push.intent.OPEN";
    public static final String ACTION_PUSH_RECEIVE = "com.parse.push.intent.RECEIVE";
    public static final String KEY_PUSH_CHANNEL = "com.parse.Channel";
    public static final String KEY_PUSH_DATA = "com.parse.Data";
    public static final String PROPERTY_PUSH_ICON = "com.parse.push.notification_icon";
    protected static final int SMALL_NOTIFICATION_MAX_CHARACTER_LIMIT = 38;
    private static final String TAG = "com.parse.ParsePushReceiver";

    protected Bitmap getLargeIcon(Context context, Intent intent) {
        return null;
    }

    protected void onPushDismiss(Context context, Intent intent) {
    }

    @Override // android.content.BroadcastReceiver
    public void onReceive(Context context, Intent intent) {
        String action = intent.getAction();
        action.hashCode();
        switch (action) {
            case "com.parse.push.intent.DELETE":
                onPushDismiss(context, intent);
                break;
            case "com.parse.push.intent.RECEIVE":
                onPushReceive(context, intent);
                break;
            case "com.parse.push.intent.OPEN":
                onPushOpen(context, intent);
                break;
        }
    }

    protected void onPushReceive(Context context, Intent intent) {
        JSONObject jSONObject;
        try {
            jSONObject = new JSONObject(intent.getStringExtra(KEY_PUSH_DATA));
        } catch (JSONException e) {
            PLog.e(TAG, "Unexpected JSONException when receiving push data: ", e);
            jSONObject = null;
        }
        String strOptString = jSONObject != null ? jSONObject.optString("action", null) : null;
        if (strOptString != null) {
            Bundle extras = intent.getExtras();
            Intent intent2 = new Intent();
            intent2.putExtras(extras);
            intent2.setAction(strOptString);
            intent2.setPackage(context.getPackageName());
            context.sendBroadcast(intent2);
        }
        Notification notification = getNotification(context, intent);
        if (notification != null) {
            ParseNotificationManager.getInstance().showNotification(context, notification);
        }
    }

    protected void onPushOpen(Context context, Intent intent) {
        Intent intent2;
        ParseAnalytics.trackAppOpenedInBackground(intent);
        String strOptString = null;
        try {
            strOptString = new JSONObject(intent.getStringExtra(KEY_PUSH_DATA)).optString(ShareConstants.MEDIA_URI, null);
        } catch (JSONException e) {
            PLog.e(TAG, "Unexpected JSONException when receiving push data: ", e);
        }
        Class<? extends Activity> activity = getActivity(context, intent);
        if (strOptString != null) {
            intent2 = new Intent("android.intent.action.VIEW", Uri.parse(strOptString));
        } else {
            intent2 = new Intent(context, activity);
        }
        intent2.putExtras(intent.getExtras());
        TaskStackBuilderHelper.startActivities(context, activity, intent2);
    }

    protected Class<? extends Activity> getActivity(Context context, Intent intent) {
        Intent launchIntentForPackage = context.getPackageManager().getLaunchIntentForPackage(context.getPackageName());
        if (launchIntentForPackage == null) {
            return null;
        }
        try {
            return Class.forName(launchIntentForPackage.getComponent().getClassName());
        } catch (ClassNotFoundException unused) {
            return null;
        }
    }

    protected int getSmallIconId(Context context, Intent intent) {
        Bundle applicationMetadata = ManifestInfo.getApplicationMetadata(context);
        int i = applicationMetadata != null ? applicationMetadata.getInt(PROPERTY_PUSH_ICON) : 0;
        return i != 0 ? i : ManifestInfo.getIconId();
    }

    private JSONObject getPushData(Intent intent) {
        try {
            return new JSONObject(intent.getStringExtra(KEY_PUSH_DATA));
        } catch (JSONException e) {
            PLog.e(TAG, "Unexpected JSONException when receiving push data: ", e);
            return null;
        }
    }

    protected Notification getNotification(Context context, Intent intent) {
        JSONObject pushData = getPushData(intent);
        if (pushData == null) {
            return null;
        }
        if (!pushData.has("alert") && !pushData.has("title")) {
            return null;
        }
        String strOptString = pushData.optString("title", ManifestInfo.getDisplayName(context));
        String strOptString2 = pushData.optString("alert", "Notification received.");
        String str = String.format(Locale.getDefault(), "%s: %s", strOptString, strOptString2);
        Bundle extras = intent.getExtras();
        Random random = new Random();
        int iNextInt = random.nextInt();
        int iNextInt2 = random.nextInt();
        String packageName = context.getPackageName();
        Intent intent2 = new Intent(ACTION_PUSH_OPEN);
        intent2.putExtras(extras);
        intent2.setPackage(packageName);
        Intent intent3 = new Intent(ACTION_PUSH_DELETE);
        intent3.putExtras(extras);
        intent3.setPackage(packageName);
        PendingIntent broadcast = PendingIntent.getBroadcast(context, iNextInt, intent2, 134217728);
        PendingIntent broadcast2 = PendingIntent.getBroadcast(context, iNextInt2, intent3, 134217728);
        NotificationCompat.Builder builder = new NotificationCompat.Builder(context);
        builder.setContentTitle(strOptString).setContentText(strOptString2).setTicker(str).setSmallIcon(getSmallIconId(context, intent)).setLargeIcon(getLargeIcon(context, intent)).setContentIntent(broadcast).setDeleteIntent(broadcast2).setAutoCancel(true).setDefaults(-1);
        if (strOptString2 != null && strOptString2.length() > 38) {
            builder.setStyle(new NotificationCompat.Builder.BigTextStyle().bigText(strOptString2));
        }
        return builder.build();
    }
}
