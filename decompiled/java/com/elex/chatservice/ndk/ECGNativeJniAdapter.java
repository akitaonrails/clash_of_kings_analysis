package com.elex.chatservice.ndk;

import android.app.Activity;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.mamager.UIManager;
import java.lang.reflect.Method;

/* JADX INFO: loaded from: classes3.dex */
public class ECGNativeJniAdapter {
    private static final String TAG = "ECGNativeJniAdapter";

    public static native void authNameAndIdCard(String str, String str2, int i);

    public static native boolean callPayment(String str, int i, int i2, String str2);

    public static native void commonMessageClick(String str);

    public static native String getAllianceInfo();

    public static native String getAudioUploadParamMd5(String str, String str2, String str3, String str4);

    public static native String getChatConfigUrls();

    public static native boolean getPushSettingSwitch(int i);

    public static native String getRedEnvelopePayData();

    public static native int getRedPackageExpireTime(String str);

    public static native int getUserCanBuyRedEnvelopeNum();

    public static native String getWebViewActivityCenterPlayerParam();

    public static native void h5CallGame(String str);

    public static native boolean isAllowAllianceChatPush();

    public static native boolean isChinaPlatForm();

    public static native boolean isCrossServerNow();

    public static native boolean isRealNameAuth();

    public static native boolean isTestServer();

    public static native boolean isVnAuditVersion();

    public static native double nativeGetRegTime();

    public static native void nativePostPayEvent(String str);

    public static native void notifyGameChatInitFinish();

    public static native void notifyIPPingCostTime(String str, int i);

    public static native void notifyKnightTeamLatestMessage(int i, String str, String str2, String str3);

    public static native void onAdMobLoadFinish(String str);

    public static native void onAdMobPlayFinish(String str, int i, int i2);

    public static native void pickRedPackage(String str);

    public static native void playInsideRewerdVideoFinishCallBack(int i, int i2);

    public static native void playLaunchVideoFinish();

    public static native void playNewPlayerGuideVideoFinish(int i);

    public static native void pushOBBattleData(String str);

    public static native void rewardUserAfterPlayAdvertise();

    public static native void saveImageToPhotoAlbumResult(boolean z);

    public static native void setInvitationCodeAndPlatform(String str, String str2);

    public static native void setParamStrFromShareUrl(String str);

    public static native void setPushSettingSwitch(int i, boolean z);

    public static native void showCrossServiceSetting(String str);

    public static native void startPlayLaunchVideo();

    public static native void viewRedPackage(String str);

    public static native void webViewCloseNotificationGame();

    public static void runOnGLThread(Runnable runnable) {
        try {
            Activity gameActivity = UIManager.getGameActivity();
            if (gameActivity != null && !gameActivity.isFinishing()) {
                for (Method method : gameActivity.getClass().getMethods()) {
                    if (method.getName().equals("runOnGLThread")) {
                        SDKLog.d(TAG, "runOnGLThread");
                        method.invoke(gameActivity, runnable);
                    }
                }
                return;
            }
            SDKLog.d(TAG, "Game activity is null or finish!");
        } catch (Exception e) {
            SDKLog.d(TAG, "runOnGLThread", e);
        }
    }
}
