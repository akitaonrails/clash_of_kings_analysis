package com.elex.chatservice.push;

import android.util.Log;
import com.elex.chatservice.config.ConfigManager;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.net.URLManager;
import com.elex.chatservice.push.PushInterface;

/* JADX INFO: loaded from: classes3.dex */
public class PushInfoManager {
    public static final String PLATFORM_AMAZON = "amazon";
    public static final String PLATFORM_BAIDU = "baidu";
    public static final String PLATFORM_GOOGLE_FCM = "googleFcm";
    public static final String PLATFORM_GOOGLE_GCM = "googleGcm";
    private static final String TAG = "PushInfoManager";
    private static final String URL = "https://cok-chat-api-config.elex-tech.net/mobilePush/bindToken";
    private static volatile boolean sUpload = false;

    public static void uploadBaiduPush(String str, String str2, String str3) {
        if (ConfigManager.getInstance().hasInit()) {
            if (isEnable()) {
                PushInterface.Factory.create(URLManager.getInstance().getFuncURL(URLManager.PUSH_TOKEN_URL_PATH, URL)).uploadBaiduPush(str, str2, str3);
            }
        } else {
            PushInfoCache.getInstance().cache(PLATFORM_BAIDU, str, str2, str3);
            uploadAfterConfigInit();
        }
    }

    public static void uploadGoogleGcmPush(String str, String str2) {
        if (ConfigManager.getInstance().hasInit()) {
            if (isEnable()) {
                sUpload = true;
                PushInterface.Factory.create(URLManager.getInstance().getFuncURL(URLManager.PUSH_TOKEN_URL_PATH, URL)).uploadGoogleGcmPush(str, str2);
                return;
            }
            return;
        }
        PushInfoCache.getInstance().cache(PLATFORM_GOOGLE_GCM, str, str2);
        uploadAfterConfigInit();
    }

    public static void uploadGoogleFcmPush(String str, String str2) {
        if (ConfigManager.getInstance().hasInit()) {
            if (isEnable()) {
                sUpload = true;
                PushInterface.Factory.create(URLManager.getInstance().getFuncURL(URLManager.PUSH_TOKEN_URL_PATH, URL)).uploadGoogleFcmPush(str, str2);
                return;
            }
            return;
        }
        PushInfoCache.getInstance().cache(PLATFORM_GOOGLE_FCM, str, str2);
        uploadAfterConfigInit();
    }

    public static void uploadAmazonPush(String str, String str2) {
        if (ConfigManager.getInstance().hasInit()) {
            if (isEnable()) {
                sUpload = true;
                PushInterface.Factory.create(URLManager.getInstance().getFuncURL(URLManager.PUSH_TOKEN_URL_PATH, URL)).uploadAmazonPush(str, str2);
                return;
            }
            return;
        }
        PushInfoCache.getInstance().cache("amazon", str, str2);
        uploadAfterConfigInit();
    }

    private static void uploadAfterConfigInit() {
        ConfigManager.getInstance().addSingleListener(new ConfigManager.Listener() { // from class: com.elex.chatservice.push.PushInfoManager.1
            @Override // com.elex.chatservice.config.ConfigManager.Listener
            public void onBefore() {
            }

            @Override // com.elex.chatservice.config.ConfigManager.Listener
            public void onAfter() {
                if (PushInfoManager.sUpload) {
                    return;
                }
                PushInfoManager.upload();
                boolean unused = PushInfoManager.sUpload = false;
            }
        });
    }

    public static void upload() {
        if (isEnable()) {
            PushInfoCache pushInfoCache = PushInfoCache.getInstance();
            if (pushInfoCache.hasCache()) {
                if (PLATFORM_BAIDU.equals(pushInfoCache.getPlatform())) {
                    uploadBaiduPush(pushInfoCache.getBaiduUserId(), pushInfoCache.getBaiduChannelId(), pushInfoCache.getReason());
                    return;
                }
                if ("amazon".equals(pushInfoCache.getPlatform())) {
                    uploadAmazonPush(pushInfoCache.getToken(), pushInfoCache.getReason());
                    return;
                } else if (PLATFORM_GOOGLE_GCM.equals(pushInfoCache.getPlatform())) {
                    uploadGoogleGcmPush(pushInfoCache.getToken(), pushInfoCache.getReason());
                    return;
                } else {
                    if (PLATFORM_GOOGLE_FCM.equals(pushInfoCache.getPlatform())) {
                        uploadGoogleFcmPush(pushInfoCache.getToken(), pushInfoCache.getReason());
                        return;
                    }
                    return;
                }
            }
            Log.d(TAG, "PushInfoCache not has cache.");
        }
    }

    private static boolean isEnable() {
        if (SwitchManager.isEnable(Constant.REPORT_PUSH_INFO)) {
            return true;
        }
        Log.d(TAG, "PushInfoManager switch is disable.");
        return false;
    }
}
