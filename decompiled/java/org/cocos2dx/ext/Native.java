package org.cocos2dx.ext;

import android.content.Context;

/* JADX INFO: loaded from: classes7.dex */
public class Native {
    public static native byte[] BlowFishDecrypt(byte[] bArr);

    public static native void DebugTimeBegin(String str, String str2);

    public static native void DebugTimeEnd(String str, String str2);

    public static native void MessageCallback(String str, String str2);

    public static native int getConnectRetryCount();

    public static native void logOut();

    public static native void nativeAPKCode(Context context);

    public static native void nativeAPKpackageName(String str);

    public static native void nativeAPPLink(String str);

    public static native void nativeAPPLinkSendImmediate(String str);

    public static native void nativeAddByteArrayToCCArray(long j, byte[] bArr, int i);

    public static native void nativeAddByteArrayToCCDictionary(long j, String str, byte[] bArr, int i);

    public static native void nativeAddCCObjectToCCArray(long j, long j2);

    public static native void nativeAddCCObjectToCCDictionary(long j, String str, long j2);

    public static native void nativeAddOrderCache(String str, String str2, String str3, String str4, String str5, String str6, String str7);

    public static native void nativeAddStringToCCArray(long j, String str);

    public static native void nativeAddStringToCCDictionary(long j, String str, String str2);

    public static native void nativeAmazonPaymentSuccess(String str, String str2, String str3, String str4, String str5, String str6);

    public static native void nativeAndroidPaymentFail();

    public static native void nativeAppendNetMsgCensus(String str, int i, boolean z);

    public static native long nativeCCArray();

    public static native long nativeCCDictionary();

    public static native void nativeCafebazaarPaymentSuccess(String str, String str2, String str3, String str4);

    public static native void nativeCheck();

    public static native void nativeClearGuideData();

    public static native void nativeCloseLoginPanel();

    public static native void nativeConnectMode(String str);

    public static native void nativeConnectioSuccess(String str);

    public static native void nativeConnectionLost(String str, String str2);

    public static native void nativeConnectionPingPong(String str, int i);

    public static native byte[] nativeData(byte[] bArr, int i);

    public static native byte[] nativeDataR(byte[] bArr, int i);

    public static native void nativeEnableQueryHistoryPurchase();

    public static native String nativeGetAFKText(int i);

    public static native String nativeGetAbFlag();

    public static native String nativeGetAccountUrl();

    public static native String nativeGetAllianceId();

    public static native String nativeGetAllianceName();

    public static native int nativeGetAllianceRank();

    public static native double nativeGetBattlePower();

    public static native String nativeGetConfig(String str);

    public static native String nativeGetFBOrderId(int i, String str);

    public static native String nativeGetFrinedList();

    public static native String nativeGetGoogleEncodedPublickey();

    public static native int nativeGetLevel();

    public static native String nativeGetNickname();

    public static native String nativeGetPaymentCallbackUrl();

    public static native String nativeGetPaymentCallbackUrlTest();

    public static native String nativeGetPaymentRequestUrl();

    public static native String nativeGetPlatformUID();

    public static native double nativeGetRegTime();

    public static native int nativeGetServerId();

    public static native String nativeGetUID();

    public static native int nativeGetVipLevel();

    public static native boolean nativeIsGECLogEnable();

    public static native void nativeNstorePaymentSuccess(String str, String str2, String str3);

    public static native void nativeOnResponse(String str, long j);

    public static native void nativePostEventLog(String str, String str2);

    public static native void nativePostNotification(String str);

    public static native void nativePostNotificationArgs(String str, String str2);

    public static native void nativePostPayErrorMsg(String str);

    public static native void nativePostScreenShotMsg();

    public static native void nativeProcessCacheData();

    public static native void nativeRemoveOrderCache(String str);

    public static native void nativeRemoveWaitInterface();

    public static native void nativeResetGame(String str);

    public static native void nativeSFSConnectError(String str, String str2);

    public static native void nativeSetABTestConfig(String str);

    public static native void nativeSetADMRegisterId(String str);

    public static native void nativeSetAdReferrer(String str);

    public static native void nativeSetAnalyticId(String str);

    public static native void nativeSetBaiduRegisterId(String str, String str2);

    public static native void nativeSetBaiduRegisterIdWithReason(String str, String str2, String str3);

    public static native void nativeSetBranchValue(String str, String str2);

    public static native void nativeSetConfig(String str, String str2);

    public static native void nativeSetConnectConfig(String str, String str2, int i);

    public static native void nativeSetFcmRegisterId(String str);

    public static native void nativeSetFromCountry(String str);

    public static native void nativeSetGaid(String str);

    public static native void nativeSetGcmRegisterId(String str);

    public static native void nativeSetGcmRegisterIdWithreason(String str, String str2);

    public static native void nativeSetIsRequestPermissionsReady(boolean z);

    public static native void nativeSetParseRegisterId(String str);

    public static native void nativeSetPhoneStateConfig(String str, String str2);

    public static native void nativeSetPlatformToken(String str, String str2);

    public static native void nativeSetPlatformUID(String str);

    public static native void nativeShowLoginPanel();

    public static native void nativeShowLogoutPanel();

    public static native void nativeShowWaitInterface();

    public static native void nativeTencentPaymentSuccess(String str, String str2, String str3);

    public static native void nativeTstorePaymentSuccess(String str, String str2, String str3);

    public static native void networkAvailable(boolean z);

    public static native void notifyGameTengXunWenJuanCommitStatus(String str, String str2, String str3, int i);

    public static native void notifyScrenntShot(String str);

    public static native void quitGame();

    public static native void requestGameSwitch(String str);

    public static void postNotification(final String str) {
        Jni.getGameActivity().runOnGLThread(new Runnable() { // from class: org.cocos2dx.ext.Native.1
            @Override // java.lang.Runnable
            public void run() {
                Native.nativePostNotification(str);
            }
        });
    }

    public static void postNotification(final String str, final String str2) {
        Jni.getGameActivity().runOnGLThread(new Runnable() { // from class: org.cocos2dx.ext.Native.2
            @Override // java.lang.Runnable
            public void run() {
                Native.nativePostNotificationArgs(str, str2);
            }
        });
    }
}
