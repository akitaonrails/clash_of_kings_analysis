package org.hcg.notifies;

import android.app.AlarmManager;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.app.job.JobInfo;
import android.app.job.JobScheduler;
import android.content.ComponentName;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.graphics.BitmapFactory;
import android.media.AudioManager;
import android.net.Uri;
import android.os.Bundle;
import android.os.PersistableBundle;
import android.text.TextUtils;
import android.util.Log;
import androidx.core.app.NotificationCompat;
import androidx.core.os.BuildCompat;
import com.amazonaws.mobileconnectors.s3.transferutility.TransferService;
import com.elex.chatservice.util.LogUtil;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.HashMap;
import net.aihelp.ui.helper.LogoutMqttHelper;
import org.apache.commons.lang3.StringUtils;
import org.hcg.IF.R;
import org.hcg.stac.empire.core.util.DebugLog;
import org.hcg.util.CommonUtil;

/* JADX INFO: loaded from: classes7.dex */
public class LocalNotificationManager {
    static final /* synthetic */ boolean $assertionsDisabled = false;
    public static final String ACTION_DATA_KEY = "com.clash.of.actionDataKey";
    public static final String ALERT_POLICY = "NOTIF_POLICY";
    public static final String BODY = "NOTIF_BODY";
    public static final String CACHE_GAME_UID_KEY = "COK_GAMEUID";
    public static final String CACHE_NOTIF_RECORD_KEY = "COK_PUSH_RECORD";
    public static final String CANCEL_ON_SELECT = "NOTIF_CANCEL_OS";
    static final String CURRENT_NOTIFICATION_CONTENT = "HFLocalNotificationContent";
    static final String CURRENT_NOTIFICATION_CONTENT_KEY = "content";
    public static final String HAS_ACTION = "NOTIF_HAS_ACTION";
    public static final String ICON_RESOURCE = "NOTIF_ICON_RESOURCE";
    public static final String MAIN_ACTIVITY_CLASS_NAME = "com.clash.of.kings.EmpireActivity";
    public static final String MAIN_ACTIVITY_CLASS_NAME_KEY = "com.clash.of.mainActivityClassNameKey";
    public static final String NOTIFICATION_CODE_KEY = "com.clash.of.notificationCodeKey";
    public static final String NOTIFICATION_CONTENT_SEPERATOR = "\n";
    static final String NOTIFICATION_UNIQUE_KEY = "com.clash.of.notify";
    public static final String NUMBER_ANNOTATION = "NOTIF_NUM_ANNOT";
    public static final String ON_GOING = "NOTIF_ONGOING";
    public static final String PLAY_SOUND = "NOTIF_PLAY_SOUND";
    public static final String PUSH_CLICK_DATA = "cok_push_click_data";
    public static final String PUSH_CLICK_DATA_TYPE = "cok_push_click_data_type";
    public static final String PUSH_MSG = "cok_push";
    public static final String PUSH_RECORD = "cok_push_record";
    public static final String PUSH_TIME = "cok_push_time";
    public static final String PUSH_TYPE = "cok_push_type";
    public static final int PUSH_TYPE_ACTIVITY = 6;
    public static final int PUSH_TYPE_ALLIANCE = 5;
    public static final int PUSH_TYPE_ARMY_BACK = 11;
    public static final int PUSH_TYPE_BATTLE = 2;
    public static final int PUSH_TYPE_BUILDING = 1;
    public static final int PUSH_TYPE_CHAT = 8;
    public static final int PUSH_TYPE_FLOWER = 12;
    public static final int PUSH_TYPE_MAIL = 3;
    public static final int PUSH_TYPE_RANKING = 13;
    public static final int PUSH_TYPE_RESPRODUCTION = 7;
    public static final int PUSH_TYPE_TIME_RWD = 9;
    public static final int PUSH_TYPE_VIP = 14;
    public static final int PUSH_TYPE_WEB = 10;
    public static final String REPEAT_UNTIL_ACKNOWLEDGE = "NOTIF_RUA";
    public static final String SOUND_KEY = "NOTIF_SOUND_KEY";
    public static final String SOUND_NAME = "NOTIF_SOUND_NAME";
    static final int STANDARD_NOTIFICATION_ID = 0;
    static final String TAG = "HFLocalNotification";
    public static final String TICKER_TEXT = "NOTIF_TICKER";
    public static final String TICKER_TEXT_TYPE = "NOTIF_TICKER_TYPE";
    public static final String TITLE = "NOTIF_TITLE";
    public static final String VIBRATE = "NOTIF_VIBRATE";
    public static String selectedNotificationCode = "";
    public static byte[] selectedNotificationData = new byte[0];
    public static boolean wasNotificationSelected = false;
    Context androidActivity;
    Context androidContext;
    private int mMaxNotificationShow = 5;
    NotificationManager notificationManager;

    private void setupSound(Context context, String str, String str2, NotificationCompat.Builder builder) {
        AudioManager audioManager = (AudioManager) context.getSystemService("audio");
        if (!"1".equals(str)) {
            "".equals(str);
        }
        Log.d(TAG, "volume soundKey " + str);
        HashMap<String, Integer> map = new HashMap<String, Integer>() { // from class: org.hcg.notifies.LocalNotificationManager.1
            {
                put("1", Integer.valueOf(R.raw.push_building));
                put("2", Integer.valueOf(R.raw.push_dark_knight));
                put("3", Integer.valueOf(R.raw.push_chat));
                put("5", Integer.valueOf(R.raw.push_chat));
                put(LogoutMqttHelper.LOGOUT_TYPE_ACTION_DISPLAY, Integer.valueOf(R.raw.push_reinforcement));
                put(LogoutMqttHelper.LOGOUT_TYPE_FORM_GOTO_PAGE, Integer.valueOf(R.raw.push_resouce_complete));
                put(LogoutMqttHelper.LOGOUT_TYPE_FORM_SUBMIT, Integer.valueOf(R.raw.push_chat));
                put("9", Integer.valueOf(R.raw.push_harbor));
                put("11", Integer.valueOf(R.raw.push_troops_return));
                put("12", Integer.valueOf(R.raw.push_resouce_full));
                put("13", Integer.valueOf(R.raw.push_reinforcement));
                put("14", Integer.valueOf(R.raw.push_resouce_full));
                put("15", Integer.valueOf(R.raw.push_country_sys));
            }
        };
        if (!str2.equals("")) {
            Log.d(TAG, "volume sound type " + str2);
            if (map.containsKey(str2)) {
                builder.setSound(Uri.parse("android.resource://" + context.getPackageName() + "/" + map.get(str2)));
            } else {
                Log.d(TAG, "volume default");
                builder.setDefaults(-1);
            }
        } else {
            Log.d(TAG, "volume default");
            builder.setDefaults(-1);
        }
        Log.d(TAG, "volume of STREAM_ALARM:" + audioManager.getStreamVolume(4));
        Log.d(TAG, "volume of STREAM_MUSIC:" + audioManager.getStreamVolume(3));
        Log.d(TAG, "volume of STREAM_NOTIFICATION:" + audioManager.getStreamVolume(5));
        Log.d(TAG, "volume of STREAM_RING:" + audioManager.getStreamVolume(2));
        Log.d(TAG, "volume of STREAM_SYSTEM:" + audioManager.getStreamVolume(1));
    }

    private void setupMiscellaneous(Intent intent, NotificationCompat.Builder builder) {
        if (intent.getExtras().getBoolean(ON_GOING)) {
            builder.setOngoing(true);
        }
    }

    public void setPushClickData(String str) {
        Log.d(DebugLog.GAME_TAG, "COK setNotifClickData" + str);
        SharedPreferences.Editor editorEdit = this.androidContext.getSharedPreferences(CACHE_NOTIF_RECORD_KEY, 0).edit();
        editorEdit.putString(PUSH_CLICK_DATA, str);
        editorEdit.commit();
    }

    public void setPushClickDataType(int i) {
        Log.d(DebugLog.GAME_TAG, "COK setPushClickDataType" + i);
        LogUtil.trackNotification("" + i);
    }

    public void sendDataToXingcloud(final String str, final String str2) {
        new Thread(new Runnable() { // from class: org.hcg.notifies.LocalNotificationManager$$ExternalSyntheticLambda2
            @Override // java.lang.Runnable
            public final void run() {
                this.f$0.m2557x9ec2ae9c(str, str2);
            }
        }).start();
    }

    /* JADX INFO: renamed from: lambda$sendDataToXingcloud$0$org-hcg-notifies-LocalNotificationManager, reason: not valid java name */
    /* synthetic */ void m2557x9ec2ae9c(String str, String str2) {
        String[] strArrSplit = str.split("\\[,\\]");
        String string = this.androidContext.getSharedPreferences(CACHE_GAME_UID_KEY, 0).getString("GAMEUID", "");
        Log.d(DebugLog.GAME_TAG, "COK sendDataToXingcloud gameUid " + string);
        String str3 = strArrSplit[2];
        if (str3 == null || "".equals(str3) || "".equals(string)) {
            return;
        }
        try {
            String str4 = "http://xa.xingcloud.com/v4/cok/" + string + "?action=" + str2 + "&type=" + strArrSplit[2] + "&device=android";
            Log.d(DebugLog.GAME_TAG, "COK sendDataToXingcloud " + str4);
            HttpURLConnection httpURLConnection = (HttpURLConnection) new URL(str4).openConnection();
            httpURLConnection.setConnectTimeout(10000);
            httpURLConnection.setReadTimeout(10000);
            Log.d(DebugLog.GAME_TAG, "COK sendDataToXingcloud " + httpURLConnection.getResponseCode());
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    private String getPushRecordString(Intent intent) {
        String string;
        Bundle extras = intent.getExtras();
        if (extras.containsKey(PUSH_TYPE) && !StringUtils.isBlank(extras.getString(PUSH_TYPE))) {
            string = extras.getString(PUSH_TYPE);
        } else {
            string = "0";
        }
        return TextUtils.join("[,]", new String[]{extras.getString(PUSH_TIME), extras.getString(BODY), string});
    }

    public void fireNotificationNew(Context context, Intent intent) {
        String string;
        if (CommonUtil.isAppInForeground()) {
            Log.d(DebugLog.GAME_TAG, "COK fireNotificationNew return due to App is running in foreground");
            return;
        }
        Log.d(DebugLog.GAME_TAG, "COK fireNotificationNew App is not running");
        Bundle extras = intent.getExtras();
        boolean z = extras.getBoolean(HAS_ACTION);
        Log.d("LNManager", "::fireNotificationNew Activity Class Name: " + z);
        int i = extras.getInt(ICON_RESOURCE);
        CharSequence string2 = extras.getString(TICKER_TEXT);
        int i2 = extras.containsKey(TICKER_TEXT_TYPE) ? extras.getInt(TICKER_TEXT_TYPE) : -1;
        Log.d("LNManager", "::fireNotificationNew tickerTextType: " + i2);
        CharSequence string3 = extras.getString(TITLE);
        String string4 = extras.getString(BODY);
        String strAddCurrentNotificationContent = addCurrentNotificationContent(string4);
        NotificationCompat.InboxStyle inboxStyle = new NotificationCompat.InboxStyle();
        String[] strArrSplit = strAddCurrentNotificationContent.split("\n");
        for (String str : strArrSplit) {
            if (str.trim().length() > 0) {
                inboxStyle.addLine(str);
            }
        }
        inboxStyle.setBigContentTitle(string3);
        NotificationCompat.Builder builder = new NotificationCompat.Builder(context, "default");
        builder.setSmallIcon(i).setLargeIcon(BitmapFactory.decodeResource(context.getResources(), R.drawable.notification_large_icon)).setContentTitle(string3).setContentText(string4).setDefaults(6).setAutoCancel(true).setTicker(string2).setPriority(1);
        builder.setNumber(strArrSplit.length);
        String string5 = extras.getString(SOUND_KEY);
        if (!extras.containsKey(PUSH_TYPE)) {
            string = "";
        } else {
            string = extras.getString(PUSH_TYPE);
        }
        setupSound(context, string5, string, builder);
        setupMiscellaneous(intent, builder);
        Intent intent2 = new Intent();
        if (z) {
            String string6 = extras.getString(MAIN_ACTIVITY_CLASS_NAME_KEY);
            byte[] byteArray = extras.getByteArray(ACTION_DATA_KEY);
            intent2.setClassName(context, "org.hcg.notifies.LocalNotificationIntentService");
            intent2.putExtra(MAIN_ACTIVITY_CLASS_NAME_KEY, string6);
            Log.d("LocalBroadcastReceiver::onReceive", "Activity Class Name: " + string6);
            intent2.putExtra(NOTIFICATION_CODE_KEY, NOTIFICATION_UNIQUE_KEY);
            intent2.putExtra(ACTION_DATA_KEY, byteArray);
            intent2.putExtra(PUSH_CLICK_DATA, getPushRecordString(intent));
            if (i2 > 0) {
                intent2.putExtra(PUSH_CLICK_DATA_TYPE, i2);
            }
        }
        intent2.setAction("android.intent.action.MAIN");
        intent2.addCategory("android.intent.category.LAUNCHER");
        builder.setContentIntent(PendingIntent.getService(context, -713992814, intent2, BuildCompat.isAtLeastS() ? 167772160 : 134217728));
        builder.setStyle(inboxStyle);
        NotificationManager notificationManager = (NotificationManager) context.getSystemService(TransferService.INTENT_KEY_NOTIFICATION);
        notificationManager.cancelAll();
        notificationManager.notify(-713992814, builder.build());
    }

    /* JADX WARN: Removed duplicated region for block: B:42:0x018d A[PHI: r8
      0x018d: PHI (r8v3 java.lang.String) = (r8v2 java.lang.String), (r8v7 java.lang.String) binds: [B:32:0x0133, B:40:0x0187] A[DONT_GENERATE, DONT_INLINE]] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public void fireNotificationNew2(android.content.Context r19, android.app.job.JobParameters r20) {
        /*
            Method dump skipped, instruction units count: 548
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: org.hcg.notifies.LocalNotificationManager.fireNotificationNew2(android.content.Context, android.app.job.JobParameters):void");
    }

    public LocalNotificationManager(Context context) {
        this.androidActivity = context;
        Context applicationContext = context.getApplicationContext();
        this.androidContext = applicationContext;
        this.notificationManager = (NotificationManager) applicationContext.getSystemService(TransferService.INTENT_KEY_NOTIFICATION);
        Log.d("LNManager", "::initialize Called with activity: " + context.toString());
    }

    public void notify(LocalNotification localNotification) {
        scheduleNotifications(localNotification);
    }

    private void scheduleNotifications(LocalNotification localNotification) {
        try {
            Log.d("LNManager", "scheduleNotifications: ");
            PersistableBundle persistableBundle = new PersistableBundle();
            persistableBundle.putString(TITLE, localNotification.title);
            persistableBundle.putString(BODY, localNotification.body);
            persistableBundle.putString(PUSH_TYPE, localNotification.pushType);
            persistableBundle.putString(PUSH_TIME, String.valueOf(System.currentTimeMillis()));
            persistableBundle.putString(TICKER_TEXT, localNotification.tickerText);
            persistableBundle.putString(NOTIFICATION_CODE_KEY, localNotification.code);
            persistableBundle.putInt(ICON_RESOURCE, localNotification.iconResourceId);
            persistableBundle.putInt(NUMBER_ANNOTATION, localNotification.numberAnnotation);
            persistableBundle.putString(SOUND_KEY, localNotification.soundKey);
            persistableBundle.putString(SOUND_NAME, localNotification.soundName);
            persistableBundle.putString(ALERT_POLICY, localNotification.alertPolicy);
            persistableBundle.putInt(VIBRATE, localNotification.vibrate ? 1 : 0);
            persistableBundle.putInt(CANCEL_ON_SELECT, localNotification.cancelOnSelect ? 1 : 0);
            persistableBundle.putInt(REPEAT_UNTIL_ACKNOWLEDGE, localNotification.repeatAlertUntilAcknowledged ? 1 : 0);
            persistableBundle.putInt(ON_GOING, localNotification.ongoing ? 1 : 0);
            persistableBundle.putInt(HAS_ACTION, localNotification.hasAction ? 1 : 0);
            persistableBundle.putInt(PLAY_SOUND, localNotification.playSound ? 1 : 0);
            if (localNotification.hasAction) {
                persistableBundle.putString(MAIN_ACTIVITY_CLASS_NAME_KEY, localNotification.activityClassName);
                Log.d("LNManager", "scheduleNotifications Activity Class Name: " + localNotification.activityClassName);
            }
            long time = localNotification.fireDate.getTime() - System.currentTimeMillis();
            Log.d("LNManager", "scheduleNotifications send notify after " + time + " mseconds with body");
            JobScheduler jobScheduler = (JobScheduler) this.androidContext.getSystemService("jobscheduler");
            JobInfo.Builder builder = new JobInfo.Builder(localNotification.notifyId, new ComponentName(this.androidContext, IFJobService.class.getName()));
            builder.setRequiresCharging(false);
            builder.setRequiredNetworkType(1);
            builder.setMinimumLatency(time);
            builder.setOverrideDeadline(time + 1000);
            builder.setExtras(persistableBundle);
            jobScheduler.schedule(builder.build());
        } catch (Exception e) {
            Log.e("LNManager", "scheduleNotifications failure");
            e.printStackTrace();
        }
    }

    public void cancel(String str) {
        cancelJob(str);
        this.notificationManager.cancel(str, 0);
    }

    private AlarmManager getAlarmManager() {
        return (AlarmManager) this.androidContext.getSystemService(NotificationCompat.CATEGORY_ALARM);
    }

    public void cancelAll() {
        cancelAllJob();
        this.notificationManager.cancelAll();
        Log.d("LNManager", "::cancelAll Called");
    }

    public void cancelJob(String str) {
        try {
            ((JobScheduler) this.androidContext.getSystemService("jobscheduler")).cancel(Integer.parseInt(str));
        } catch (Exception e) {
            Log.d("LNManager", "::cancelJob Exception: " + e.getMessage());
            e.printStackTrace();
        }
    }

    public void cancelAllJob() {
        try {
            ((JobScheduler) this.androidContext.getSystemService("jobscheduler")).cancelAll();
        } catch (Exception e) {
            Log.d("LNManager", "::cancelJob Exception: " + e.getMessage());
            e.printStackTrace();
        }
    }

    public int getMaxNotificationShow() {
        return this.mMaxNotificationShow;
    }

    public void setMaxNotificationShow(int i) {
        if (i > 0) {
            this.mMaxNotificationShow = i;
        }
    }

    public String addCurrentNotificationContent(String str) {
        Log.d(TAG, "local notify add content: " + str);
        SharedPreferences notificationContentSP = getNotificationContentSP();
        String string = notificationContentSP.getString("content", "");
        Log.d(TAG, "local notify get current content: " + string);
        StringBuilder sb = new StringBuilder(str);
        int i = this.mMaxNotificationShow + (-1);
        if (i > 4) {
            i = 4;
        }
        if (string != null && string.length() > 0) {
            String[] strArrSplit = string.split("\n");
            for (int i2 = 0; i2 < strArrSplit.length && i2 < i; i2++) {
                String str2 = strArrSplit[i2];
                if (!str.equals(str2)) {
                    sb.append("\n");
                    sb.append(str2);
                }
            }
        }
        SharedPreferences.Editor editorEdit = notificationContentSP.edit();
        String string2 = sb.toString();
        editorEdit.putString("content", string2);
        editorEdit.commit();
        Log.d(TAG, "local notify new content: " + string2);
        return string2;
    }

    public String getCurrentNotificationContent() {
        return getNotificationContentSP().getString("content", "");
    }

    public void clearCurrentNotificationContent() {
        SharedPreferences.Editor editorEdit = getNotificationContentSP().edit();
        editorEdit.clear();
        editorEdit.commit();
    }

    private SharedPreferences getNotificationContentSP() {
        return this.androidContext.getSharedPreferences(CURRENT_NOTIFICATION_CONTENT, 0);
    }

    public void persistNotification(LocalNotification localNotification) {
        Log.d("LNManager", "::persistNotification Notification: " + localNotification.code);
        localNotification.serialize(this.androidContext.getSharedPreferences(TAG, 0));
    }

    public void unpersistNotification(String str) {
        Log.d("LNManager", "::unpersistNotification Notification: " + str);
        SharedPreferences.Editor editorEdit = this.androidContext.getSharedPreferences(TAG, 0).edit();
        editorEdit.remove(str);
        editorEdit.commit();
    }

    public void unpersistAllNotifications() {
        Log.d("LNManager", "::unpersistAllNotifications Called");
        SharedPreferences.Editor editorEdit = this.androidContext.getSharedPreferences(TAG, 0).edit();
        editorEdit.clear();
        editorEdit.commit();
    }
}
