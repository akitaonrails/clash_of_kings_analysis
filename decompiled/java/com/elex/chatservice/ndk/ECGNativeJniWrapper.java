package com.elex.chatservice.ndk;

import android.app.Activity;
import android.util.Log;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.mamager.UIManager;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.ntptime.TrueTime;
import com.elex.chatservice.net.WebSocketManager;
import com.elex.chatservice.util.LogUtil;
import java.lang.reflect.Method;
import java.util.HashMap;
import java.util.Locale;
import java.util.concurrent.Callable;
import java.util.concurrent.FutureTask;
import java.util.concurrent.TimeUnit;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes3.dex */
public final class ECGNativeJniWrapper {
    private static final String GLTHRED_METHOD = "runOnGLThread";
    private static final String TAG = "ECGNativeJniAdapter";
    private static final int TIMEOUT = 5;
    private static Method sGLThreadMethod;
    private static Activity sGameActivity;

    public static void authNameAndIdCard(String str, String str2, int i) {
    }

    public static boolean callPayment(String str, int i, int i2, String str2) {
        return false;
    }

    public static String getAudioUploadParamMd5(String str, String str2, String str3, String str4) {
        return null;
    }

    public static boolean getPushSettingSwitch(int i) {
        return false;
    }

    public static String getRedEnvelopePayData() {
        return null;
    }

    public static int getUserCanBuyRedEnvelopeNum() {
        return 0;
    }

    public static String getWebViewActivityCenterPlayerParam() {
        return null;
    }

    public static boolean isAllowAllianceChatPush() {
        return false;
    }

    public static boolean isChinaPlatForm() {
        return false;
    }

    public static boolean isCrossServerNow() {
        return false;
    }

    public static boolean isRealNameAuth() {
        return false;
    }

    public static boolean isVnAuditVersion() {
        return false;
    }

    public static void notifyGameChatInitFinish() {
    }

    public static void notifyIPPingCostTime(String str, int i) {
    }

    public static void onAdMobLoadFinish(String str) {
    }

    public static void onAdMobPlayFinish(String str, int i, int i2) {
    }

    public static void playInsideRewerdVideoFinishCallBack(int i, int i2) {
    }

    public static void playLaunchVideoFinish() {
    }

    public static void rewardUserAfterPlayAdvertise() {
    }

    public static void setInvitationCodeAndPlatform(String str, String str2) {
    }

    public static void setParamStrFromShareUrl(String str) {
    }

    public static void setPushSettingSwitch(int i, boolean z) {
    }

    public static void showCrossServiceSetting(String str) {
    }

    public static void startPlayLaunchVideo() {
    }

    public static void webViewCloseNotificationGame() {
    }

    public static String getAllianceInfo() {
        return (String) runOnGLThreadForResult(new Callable<String>() { // from class: com.elex.chatservice.ndk.ECGNativeJniWrapper.1
            @Override // java.util.concurrent.Callable
            public String call() {
                return ECGNativeJniAdapter.getAllianceInfo();
            }
        });
    }

    public static int getRedPackageExpireTime(final String str) {
        try {
            Integer num = (Integer) runOnGLThreadForResult(new Callable<Integer>() { // from class: com.elex.chatservice.ndk.ECGNativeJniWrapper.2
                /* JADX WARN: Can't rename method to resolve collision */
                @Override // java.util.concurrent.Callable
                public Integer call() {
                    return Integer.valueOf(ECGNativeJniAdapter.getRedPackageExpireTime(str));
                }
            });
            if (num == null) {
                return 0;
            }
            return num.intValue();
        } catch (Exception e) {
            SDKLog.d(TAG, "getRedPackageExpireTime", e);
            return 0;
        }
    }

    public static void viewRedPackage(final String str) {
        try {
            runOnGLThread(new Runnable() { // from class: com.elex.chatservice.ndk.ECGNativeJniWrapper.3
                @Override // java.lang.Runnable
                public void run() {
                    ECGNativeJniAdapter.viewRedPackage(str);
                }
            });
        } catch (Exception e) {
            SDKLog.d(TAG, "viewRedPackage", e);
        }
    }

    public static void pickRedPackage(final String str) {
        try {
            runOnGLThread(new Runnable() { // from class: com.elex.chatservice.ndk.ECGNativeJniWrapper.4
                @Override // java.lang.Runnable
                public void run() {
                    ECGNativeJniAdapter.pickRedPackage(str);
                }
            });
        } catch (Exception e) {
            SDKLog.d(TAG, "pickRedPackage", e);
        }
    }

    public static void h5CallGame(final String str) {
        try {
            runOnGLThread(new Runnable() { // from class: com.elex.chatservice.ndk.ECGNativeJniWrapper.5
                @Override // java.lang.Runnable
                public void run() {
                    ECGNativeJniAdapter.h5CallGame(str);
                }
            });
        } catch (Exception e) {
            SDKLog.d(TAG, "h5CallGame", e);
        }
    }

    public static void saveImageToPhotoAlbumResult(final boolean z) {
        try {
            runOnGLThread(new Runnable() { // from class: com.elex.chatservice.ndk.ECGNativeJniWrapper.6
                @Override // java.lang.Runnable
                public void run() {
                    ECGNativeJniAdapter.saveImageToPhotoAlbumResult(z);
                }
            });
        } catch (Exception e) {
            SDKLog.d(TAG, "saveImageToPhotoAlbumResult", e);
        }
    }

    public static void commonMessageClick(final String str) {
        try {
            runOnGLThread(new Runnable() { // from class: com.elex.chatservice.ndk.ECGNativeJniWrapper.7
                @Override // java.lang.Runnable
                public void run() {
                    ECGNativeJniAdapter.commonMessageClick(str);
                }
            });
        } catch (Exception e) {
            SDKLog.d(TAG, "commonMessageClick", e);
        }
    }

    public static void playNewPlayerGuideVideoFinish(final int i) {
        try {
            runOnGLThread(new Runnable() { // from class: com.elex.chatservice.ndk.ECGNativeJniWrapper$$ExternalSyntheticLambda2
                @Override // java.lang.Runnable
                public final void run() {
                    ECGNativeJniAdapter.playNewPlayerGuideVideoFinish(i);
                }
            });
        } catch (Exception e) {
            SDKLog.d(TAG, "playNewPlayerGuideVideoFinish", e);
        }
    }

    public static double getRegTime() {
        return Double.valueOf(ECGNativeJniAdapter.nativeGetRegTime()).longValue();
    }

    public static void postChatEventToNative(String str, HashMap<String, Object> map) {
        if (SwitchManager.isDisable(Constant.CHAT_OPT_LOG_EVENT_TOGGLE)) {
            SDKLog.d(TAG, "开关没有打开，postChatEventToNative不可用");
            return;
        }
        if (ChatServiceController.isEmulator) {
            SDKLog.d(TAG, "模拟器上报事件丢弃");
            return;
        }
        map.put("chatServerInfo", WebSocketManager.getInstance().getCurrentServerInfo());
        try {
            map.put("isNtpTimeEnable", Boolean.valueOf(TrueTime.isInitialized()));
            try {
                map.put("deviceInfo", (String) Class.forName("org.hcg.util.DeviceUtil").getMethod("getDeviceInfos", null).invoke(null, null));
            } catch (Exception unused) {
            }
            try {
                Boolean bool = (Boolean) Class.forName("org.hcg.IF.NetClientManager").getMethod("isNetWorkOK", null).invoke(null, null);
                bool.booleanValue();
                map.put("isGameServerAvailable", bool);
            } catch (Exception unused2) {
            }
            try {
                Boolean bool2 = (Boolean) Class.forName("org.hcg.util.CommonUtil").getMethod("isAppInForeground", null).invoke(null, null);
                bool2.booleanValue();
                map.put("isAppInForeground", bool2);
            } catch (Exception unused3) {
            }
            LogUtil.printVariablesWithFuctionName(4, TAG, str, map);
            try {
                Class.forName("org.cocos2dx.ext.CppCallJava").getMethod("sendBiEvent", String.class, HashMap.class).invoke(null, str, map);
            } catch (Exception unused4) {
            }
        } catch (Exception e) {
            SDKLog.d(TAG, "postChatEventToNative", e);
        }
    }

    public static void postPayEventToNative(final ECGNdkConstant eCGNdkConstant, final String str) {
        try {
            runOnGLThread(new Runnable() { // from class: com.elex.chatservice.ndk.ECGNativeJniWrapper$$ExternalSyntheticLambda0
                @Override // java.lang.Runnable
                public final void run() {
                    ECGNativeJniWrapper.lambda$postPayEventToNative$1(eCGNdkConstant, str);
                }
            });
        } catch (Exception e) {
            SDKLog.d(TAG, "postPayEventToNative", e);
        }
    }

    static /* synthetic */ void lambda$postPayEventToNative$1(ECGNdkConstant eCGNdkConstant, String str) {
        String string;
        if (eCGNdkConstant == null) {
            return;
        }
        if (eCGNdkConstant.getCode() == ECGNdkConstant.PAY_FAILED.getCode() || eCGNdkConstant.getCode() == ECGNdkConstant.PAY_EXCEPTION.getCode() || eCGNdkConstant.getCode() == ECGNdkConstant.PAY_UNKNOW.getCode()) {
            JSONObject jSONObject = new JSONObject();
            try {
                try {
                    jSONObject.put("errorCode", eCGNdkConstant.getCode());
                    jSONObject.put("actionName", eCGNdkConstant.getAction());
                    jSONObject.put("errorMessage", str);
                    string = jSONObject.toString();
                } catch (JSONException unused) {
                    string = String.format(Locale.US, "{\"errorCode\":%d,\"actionName\":%s,\"errorMessage\":%s}", Integer.valueOf(ECGNdkConstant.PAY_EXCEPTION.getCode()), ECGNdkConstant.PAY_EXCEPTION.getAction(), str);
                }
                Log.i("PAYResult", string);
                ECGNativeJniAdapter.nativePostPayEvent(string);
            } catch (Throwable th) {
                Log.i("PAYResult", "");
                ECGNativeJniAdapter.nativePostPayEvent("");
                throw th;
            }
        }
    }

    public static void notifyKnightTeamLatestMessage(final int i, final String str, final String str2, final String str3) {
        try {
            runOnGLThread(new Runnable() { // from class: com.elex.chatservice.ndk.ECGNativeJniWrapper$$ExternalSyntheticLambda1
                @Override // java.lang.Runnable
                public final void run() {
                    ECGNativeJniAdapter.notifyKnightTeamLatestMessage(i, str, str2, str3);
                }
            });
        } catch (Exception e) {
            SDKLog.d(TAG, "notifyKnightTeamLatestMessage", e);
        }
    }

    private static <T> T runOnGLThreadForResult(Callable<T> callable) {
        try {
            FutureTask futureTask = new FutureTask(callable);
            runOnGLThread(futureTask);
            return (T) futureTask.get(5L, TimeUnit.SECONDS);
        } catch (Exception e) {
            SDKLog.d(TAG, "runOnGLThreadForResult", e);
            return null;
        }
    }

    private static void runOnGLThread(Runnable runnable) {
        Activity activity;
        try {
            checkGLThread();
            Method method = sGLThreadMethod;
            if (method == null || (activity = sGameActivity) == null) {
                return;
            }
            method.invoke(activity, runnable);
        } catch (Exception e) {
            SDKLog.d(TAG, GLTHRED_METHOD, e);
        }
    }

    private static void checkGLThread() {
        Activity activity = sGameActivity;
        if (activity == null || activity.isFinishing()) {
            sGameActivity = UIManager.getGameActivity();
        }
        Activity activity2 = sGameActivity;
        if (activity2 == null || activity2.isFinishing()) {
            throw new IllegalStateException("GameActivity is null or finish!");
        }
        if (sGLThreadMethod == null) {
            for (Method method : sGameActivity.getClass().getMethods()) {
                if (method != null && GLTHRED_METHOD.equals(method.getName())) {
                    sGLThreadMethod = method;
                    return;
                }
            }
        }
        if (sGLThreadMethod == null) {
            throw new IllegalStateException("Game GLThread not found!");
        }
    }
}
