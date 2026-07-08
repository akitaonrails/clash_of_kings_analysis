package org.hcg.notifies;

import android.app.NotificationManager;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageInfo;
import android.content.pm.PackageManager;
import android.os.AsyncTask;
import android.util.Log;
import com.amazonaws.mobileconnectors.s3.transferutility.TransferService;
import com.elex.chatservice.push.PushInfoManager;
import com.elex.chatservice.util.NotificationsUtils;
import com.google.android.gcm.GCMAsyncTask;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;
import net.aihelp.ui.helper.LogoutMqttHelper;
import org.apache.commons.lang3.StringUtils;
import org.cocos2dx.ext.Native;
import org.hcg.IF.IF;
import org.hcg.IF.R;
import org.hcg.util.GameContext;

/* JADX INFO: loaded from: classes7.dex */
public class AmazonNotificationManager {
    private static String TAG = "COK MultiNotification AmazonNotificationManager";
    private static PushType pushType = PushType.BAIDU;
    private static String gcmId = "";

    public enum PushType {
        GCM,
        ADM,
        BAIDU,
        FCM
    }

    public static void doWhenLogin() {
        Log.d(TAG, "doWhenLogin");
        GameContext.getGameInstance().registerPushService();
    }

    public static void doRegisterPushService() {
        Log.d(TAG, "doRegisterPushService");
        clearCache();
        getPushType();
        doRegisterPushAccount();
    }

    private static boolean hasPermissionsForStatusBar() {
        return NotificationsUtils.allowNotification(GameContext.getActivityInstance().getApplicationContext());
    }

    /* JADX INFO: renamed from: org.hcg.notifies.AmazonNotificationManager$2, reason: invalid class name */
    static /* synthetic */ class AnonymousClass2 {
        static final /* synthetic */ int[] $SwitchMap$org$hcg$notifies$AmazonNotificationManager$PushType;

        static {
            int[] iArr = new int[PushType.values().length];
            $SwitchMap$org$hcg$notifies$AmazonNotificationManager$PushType = iArr;
            try {
                iArr[PushType.FCM.ordinal()] = 1;
            } catch (NoSuchFieldError unused) {
            }
            try {
                $SwitchMap$org$hcg$notifies$AmazonNotificationManager$PushType[PushType.GCM.ordinal()] = 2;
            } catch (NoSuchFieldError unused2) {
            }
        }
    }

    public static void doRegisterPushAccount() {
        Log.d(TAG, "doRegisterPushAccount " + pushType + " for push");
        int i = AnonymousClass2.$SwitchMap$org$hcg$notifies$AmazonNotificationManager$PushType[pushType.ordinal()];
        if (i == 1) {
            GameContext.getGamePublisher().registerFCM();
        } else {
            if (i != 2) {
                return;
            }
            GameContext.getGameInstance().runOnUiThread(new Runnable() { // from class: org.hcg.notifies.AmazonNotificationManager.1
                @Override // java.lang.Runnable
                public void run() {
                    try {
                        new GCMAsyncTask().executeOnExecutor(AsyncTask.THREAD_POOL_EXECUTOR, GameContext.getActivityInstance());
                        Executors.newSingleThreadScheduledExecutor().schedule(new Runnable() { // from class: org.hcg.notifies.AmazonNotificationManager.1.1
                            @Override // java.lang.Runnable
                            public void run() {
                                if (StringUtils.isBlank(AmazonNotificationManager.gcmId)) {
                                    AmazonNotificationManager.doWhenRegisterGCMError();
                                }
                            }
                        }, 30L, TimeUnit.SECONDS);
                    } catch (Exception e) {
                        System.out.println("AmazonNM doRegisterPushAccount" + e.getMessage());
                    }
                }
            });
        }
    }

    private static void clearCache() {
        gcmId = "";
    }

    public static void doWhenRegisteredGCM(String str) {
        String str2;
        Log.d(TAG, "doWhenRegisteredGCM : " + str);
        gcmId = str;
        if (str == null || str.trim().length() == 0) {
            if (hasPermissionsForStatusBar()) {
                Log.e("@@fasong-g-y", "" + str);
                str2 = LogoutMqttHelper.LOGOUT_TYPE_FORM_DISPLAY;
            } else {
                Log.e("@@fasong-g-n", "" + str);
                str2 = "5";
            }
        } else if (hasPermissionsForStatusBar()) {
            Log.e("@@fasong-g-y", "" + str);
            str2 = LogoutMqttHelper.LOGOUT_TYPE_ACTION_DISPLAY;
        } else {
            Log.e("@@fasong-g-n", "" + str);
            str2 = LogoutMqttHelper.LOGOUT_TYPE_FORM_GOTO_PAGE;
        }
        Native.nativeSetGcmRegisterIdWithreason(str, str2);
        PushInfoManager.uploadGoogleGcmPush(str, str2);
    }

    public static void doWhenRegisterGCMError() {
        pushType = PushType.BAIDU;
        doRegisterPushAccount();
    }

    public static void doWhenRegisteredBaidu(String str, String str2) {
        String str3 = "0";
        if (hasPermissionsForStatusBar()) {
            Log.e("@@fasong-b-y", "channelId:" + str + "....userId:" + str2 + ":stab:1:gcmid:" + gcmId);
            if ((str2.equals("") || str.equals("")) && (str2.equals("") || str.equals(""))) {
                str3 = "1";
            }
        } else {
            Log.e("@@fasong-b-n", "channelId:" + str + "....userId:" + str2 + ":stab:1:gcmid:" + gcmId);
            if (!str2.equals("") && !str.equals("")) {
                str3 = "2";
            } else if (str2.equals("") || str.equals("")) {
                str3 = "3";
            }
        }
        Native.nativeSetBaiduRegisterIdWithReason(str, str2, str3);
        PushInfoManager.uploadBaiduPush(str, str2, str3);
    }

    public static void doWhenRegisteredADM(String str) {
        Native.nativeSetADMRegisterId(str);
        PushInfoManager.uploadAmazonPush(str, "0");
    }

    public static void doWhenGetMsg(Context context, String str, int i, String str2) {
        Log.d(TAG, "get msg " + str + "  msgType:" + i);
        Intent intent = new Intent();
        String string = context.getString(R.string.app_name);
        intent.putExtra(LocalNotificationManager.BODY, str);
        intent.putExtra(LocalNotificationManager.PUSH_TIME, String.valueOf(System.currentTimeMillis()));
        intent.putExtra(LocalNotificationManager.TITLE, string);
        intent.putExtra(LocalNotificationManager.TICKER_TEXT, str);
        intent.putExtra(LocalNotificationManager.TICKER_TEXT_TYPE, i);
        intent.putExtra(LocalNotificationManager.PUSH_TYPE, str2);
        intent.putExtra(LocalNotificationManager.ICON_RESOURCE, R.drawable.notification_icon);
        intent.putExtra(LocalNotificationManager.HAS_ACTION, true);
        intent.putExtra(LocalNotificationManager.SOUND_KEY, "");
        intent.putExtra(LocalNotificationManager.NUMBER_ANNOTATION, 1);
        intent.putExtra(LocalNotificationManager.MAIN_ACTIVITY_CLASS_NAME_KEY, "com.clash.of.kings.COK");
        intent.setAction("org.hcg.stac.empire.intent.action.IF");
        NotificationManager notificationManager = (NotificationManager) context.getSystemService(TransferService.INTENT_KEY_NOTIFICATION);
        if (notificationManager != null) {
            try {
                notificationManager.cancelAll();
            } catch (SecurityException e) {
                Log.d(TAG, "SecurityException: " + e.getMessage());
            }
        }
        new LocalNotificationManager(context).fireNotificationNew(context, intent);
    }

    public static void doWhenGetMsg(Context context, String str) {
        Log.d(TAG, "get msg " + str);
        Intent intent = new Intent();
        String string = context.getString(R.string.app_name);
        intent.putExtra(LocalNotificationManager.BODY, str);
        intent.putExtra(LocalNotificationManager.PUSH_TIME, String.valueOf(System.currentTimeMillis()));
        intent.putExtra(LocalNotificationManager.TITLE, string);
        intent.putExtra(LocalNotificationManager.TICKER_TEXT, str);
        intent.putExtra(LocalNotificationManager.ICON_RESOURCE, R.drawable.notification_icon);
        intent.putExtra(LocalNotificationManager.HAS_ACTION, true);
        intent.putExtra(LocalNotificationManager.SOUND_KEY, "");
        intent.putExtra(LocalNotificationManager.NUMBER_ANNOTATION, 1);
        intent.putExtra(LocalNotificationManager.MAIN_ACTIVITY_CLASS_NAME_KEY, "com.clash.of.kings.COK");
        intent.setAction("org.hcg.stac.empire.intent.action.IF");
        NotificationManager notificationManager = (NotificationManager) context.getSystemService(TransferService.INTENT_KEY_NOTIFICATION);
        if (notificationManager != null) {
            try {
                notificationManager.cancelAll();
            } catch (SecurityException e) {
                Log.d(TAG, "SecurityException: " + e.getMessage());
            }
        }
        new LocalNotificationManager(context).fireNotificationNew(context, intent);
    }

    public static PushType getPushType() {
        if (deviceSupportFCM()) {
            pushType = PushType.FCM;
        } else if (deviceSupportsGCM()) {
            if (hasPermissions(new String[]{"android.permission.INTERNET", "android.permission.ACCESS_NETWORK_STATE", "android.permission.WAKE_LOCK", "com.google.android.c2dm.permission.RECEIVE", getPackageName() + ".permission.C2D_MESSAGE"})) {
                pushType = PushType.GCM;
            } else {
                Log.w(TAG, "Using GCM for push, but some of the manifest is missing!");
            }
        } else if (deviceSupportsADM()) {
            pushType = PushType.ADM;
        }
        Log.d(TAG, "Using " + pushType + " for push");
        return pushType;
    }

    private static PackageManager getPackageManager() {
        return GameContext.getActivityInstance().getPackageManager();
    }

    private static String getPackageName() {
        return GameContext.getActivityInstance().getPackageName();
    }

    private static PackageInfo getPackageInfo(String str) {
        if (IF.isPrivacyAgreed) {
            try {
                return getPackageManager().getPackageInfo(str, 0);
            } catch (PackageManager.NameNotFoundException unused) {
            }
        }
        return null;
    }

    private static boolean deviceSupportsGCM() {
        return getPackageInfo("com.google.android.gsf") != null;
    }

    private static boolean deviceSupportFCM() {
        return GameContext.getGamePublisher().isSupportFCM();
    }

    private static boolean hasPermissions(String[] strArr) {
        for (String str : strArr) {
            if (getPackageManager().checkPermission(str, getPackageName()) != 0) {
                Log.w(TAG, "permission [" + str + "] is missing!");
                return false;
            }
        }
        return true;
    }

    private static boolean deviceSupportsADM() {
        try {
            Class.forName("com.amazon.device.messaging.ADM");
            return true;
        } catch (ClassNotFoundException unused) {
            return false;
        }
    }
}
