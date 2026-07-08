package org.hcg.IF;

import android.content.Intent;
import android.content.SharedPreferences;
import android.util.Log;
import androidx.work.PeriodicWorkRequest;
import io.branch.referral.Branch;
import io.branch.referral.BranchError;
import io.branch.referral.BranchShortLinkBuilder;
import java.util.Calendar;
import java.util.Date;
import java.util.concurrent.Executors;
import java.util.concurrent.ScheduledExecutorService;
import java.util.concurrent.ScheduledFuture;
import java.util.concurrent.TimeUnit;
import org.cocos2dx.ext.Native;
import org.hcg.notifies.LocalNotification;
import org.hcg.notifies.LocalNotificationManager;
import org.hcg.stac.empire.core.util.DebugLog;
import org.hcg.util.AOEUtil;
import org.hcg.util.GameContext;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes7.dex */
public class Jni {
    private static ScheduledFuture<?> disconnectFuture;
    private static ScheduledExecutorService disconnectService = Executors.newSingleThreadScheduledExecutor();
    private static int lastSeconds = 0;
    private static LocalNotificationManager manager;
    private static int notifyCount;

    public static native String nativeGetAppId();

    public static void setTestinUser(String str) {
    }

    public static void showContactUsView(String str) {
    }

    public static void showNewsView(String str) {
    }

    private static LocalNotificationManager getManager() {
        if (manager == null) {
            manager = new LocalNotificationManager(GameContext.getActivityInstance());
        }
        return manager;
    }

    public static void cancelNotification(int i) {
        ScheduledFuture<?> scheduledFuture;
        if (i == 987 && (scheduledFuture = disconnectFuture) != null) {
            scheduledFuture.cancel(false);
        } else {
            cancel(Integer.toString(i));
        }
    }

    public static void pushNotification(int i, int i2, String str, String str2, String str3, int i3) {
        ScheduledFuture<?> scheduledFuture;
        if (i == 987 && ((scheduledFuture = disconnectFuture) == null || scheduledFuture.isCancelled() || disconnectFuture.isDone())) {
            disconnectFuture = disconnectService.schedule(new Runnable() { // from class: org.hcg.IF.Jni.1
                @Override // java.lang.Runnable
                public void run() {
                    Log.d("TimerTask", "Net disconnect");
                }
            }, PeriodicWorkRequest.MIN_PERIODIC_FLEX_MILLIS, TimeUnit.MILLISECONDS);
        } else {
            sendNotify(i, str, str, i2, Integer.toString(i), str2, str3, i3);
        }
    }

    public static void sendNotify(int i, String str, String str2, int i2, String str3, String str4, String str5, int i3) {
        notifyCount++;
        Log.d("LocalNotify", "send notify after " + i2 + " seconds with body: " + str2 + "   messageType:" + i3);
        StringBuilder sb = new StringBuilder("local notification seconds after adjust: ");
        sb.append(i2);
        Log.d("LocalNotify", sb.toString());
        LocalNotification localNotification = new LocalNotification(GameContext.getActivityInstance().getClass().getName());
        localNotification.code = str3;
        Calendar calendar = Calendar.getInstance();
        calendar.setTimeInMillis(System.currentTimeMillis());
        calendar.add(13, i2);
        localNotification.notifyId = i;
        localNotification.fireDate = new Date(System.currentTimeMillis() + ((long) (i2 * 1000)));
        localNotification.repeatInterval = 0;
        localNotification.body = str2;
        localNotification.pushType = str5;
        localNotification.title = IF.getContext().getString(R.string.app_name);
        localNotification.numberAnnotation = notifyCount;
        localNotification.iconResourceId = R.drawable.notification_icon;
        localNotification.soundKey = str4;
        localNotification.vibrate = true;
        localNotification.messageType = i3;
        localNotification.actionData = new byte[0];
        getManager().notify(localNotification);
        getManager().persistNotification(localNotification);
    }

    public static String getPushRecordData() {
        SharedPreferences sharedPreferences = GameContext.getActivityInstance().getSharedPreferences(LocalNotificationManager.CACHE_NOTIF_RECORD_KEY, 0);
        Log.d(DebugLog.GAME_TAG, "COK getPushRecordData" + sharedPreferences.getString(LocalNotificationManager.PUSH_RECORD, ""));
        return sharedPreferences.getString(LocalNotificationManager.PUSH_RECORD, "");
    }

    public static String getPushClickData() {
        SharedPreferences sharedPreferences = GameContext.getActivityInstance().getSharedPreferences(LocalNotificationManager.CACHE_NOTIF_RECORD_KEY, 0);
        Log.d(DebugLog.GAME_TAG, "COK getPushClickData" + sharedPreferences.getString(LocalNotificationManager.PUSH_CLICK_DATA, ""));
        return sharedPreferences.getString(LocalNotificationManager.PUSH_CLICK_DATA, "");
    }

    public static void clearPushCache() {
        SharedPreferences.Editor editorEdit = GameContext.getActivityInstance().getSharedPreferences(LocalNotificationManager.CACHE_NOTIF_RECORD_KEY, 0).edit();
        editorEdit.clear();
        editorEdit.commit();
    }

    private static int adjustTime(int i) {
        int i2 = lastSeconds;
        if (i2 > 0 && i - i2 < 3600) {
            i += 3600;
        }
        if (i < 1200) {
            Log.d("LocalNotify", "seconds less then 1200, reset to 1200");
            i = 1200;
        }
        lastSeconds = i;
        Date date = new Date();
        date.setTime(date.getTime() + ((long) (i * 1000)));
        int hours = date.getHours();
        Log.d("LocalNotify", "adjust time for hours: " + hours + " date:" + date);
        if (hours < 9 || hours >= 22) {
            return i + ((hours < 9 ? 9 - hours : 33 - hours) * 3600);
        }
        return i;
    }

    public static void cancel(String str) {
        if ("-1".equals(str)) {
            getManager().cancelAll();
            getManager().unpersistAllNotifications();
        } else {
            getManager().cancel(str);
            getManager().unpersistNotification(str);
        }
    }

    public static void cancelAll() {
        Log.d("LocalNotify", "start cancel all");
        getManager().cancelAll();
        getManager().unpersistAllNotifications();
        getManager().clearCurrentNotificationContent();
        Log.d("LocalNotify", "end cancel all");
    }

    public static String getMD5String(String str) {
        return AOEUtil.MD5.getMD5Str(str);
    }

    public static void recordCmd(String str) {
        System.out.print("setCmd " + str);
        IF.getInstance().recordCmd(str);
    }

    public static String clipboardGetText() {
        try {
            return IF.getInstance().clipboard.getText().toString();
        } catch (Exception unused) {
            return "";
        }
    }

    public static void clipboardSetText(final String str) {
        IF.getInstance().runOnUiThread(new Runnable() { // from class: org.hcg.IF.Jni$$ExternalSyntheticLambda0
            @Override // java.lang.Runnable
            public final void run() {
                IF.getInstance().clipboard.setText(str);
            }
        });
    }

    public static boolean isNetworkAvailable() {
        return AOEUtil.isNetworkAvailable(IF.getInstance());
    }

    public static void finishGame() {
        IF.getInstance().finishGame();
    }

    public static void writeLog(String str) {
        Log.d("call_by_2dx", str);
    }

    public static void doSetBranch(String str, String str2) {
        Log.d("branch::", "doSetBranch");
        JSONObject jSONObject = new JSONObject();
        try {
            jSONObject.put(str, str2);
        } catch (Exception unused) {
        }
        BranchShortLinkBuilder branchShortLinkBuilder = new BranchShortLinkBuilder(IF.getContext());
        branchShortLinkBuilder.setParameters(jSONObject);
        branchShortLinkBuilder.generateShortUrl(new Branch.BranchLinkCreateListener() { // from class: org.hcg.IF.Jni.2
            @Override // io.branch.referral.Branch.BranchLinkCreateListener
            public void onLinkCreate(String str3, BranchError branchError) {
                Log.d("branch::", str3);
                Native.postNotification("branch", str3);
            }
        });
    }

    public static void redeemCredit(int i) {
        Branch.getInstance(IF.getContext()).redeemRewards(i);
    }

    public static int getCredit() {
        return Branch.getInstance(IF.getContext()).getCredits();
    }

    public static void saveCrashPID() {
        IF.getInstance().saveCrashPID();
    }

    public static void relogin() {
        Intent launchIntentForPackage = IF.getInstance().getBaseContext().getPackageManager().getLaunchIntentForPackage(IF.getInstance().getBaseContext().getPackageName());
        launchIntentForPackage.addFlags(67108864);
        IF.getInstance().finish();
        IF.getInstance().startActivity(launchIntentForPackage);
        System.exit(0);
    }
}
