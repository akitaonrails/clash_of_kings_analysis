package org.cocos2dx.ext;

import android.content.ActivityNotFoundException;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import android.util.Log;
import androidx.core.net.MailTo;
import com.clash.of.share.ShareContent;
import com.clash.of.share.ShareManager;
import com.clash.of.vk.VkShareUtil;
import com.clash.of.weixin.WeixinUtil;
import com.elex.chatservice.chatui.webview.WebViewActivity;
import java.io.File;
import java.lang.reflect.Method;
import java.text.SimpleDateFormat;
import java.util.HashMap;
import java.util.Map;
import net.aihelp.chatservice.ElvaChatServiceHelper;
import org.apache.commons.lang3.StringUtils;
import org.hcg.IF.IF;
import org.hcg.IF.LanguageAdaptation;
import org.hcg.stac.empire.core.util.DebugLog;
import org.hcg.stac.empire.pay.PayItemData;
import org.hcg.util.CommonUtil;
import org.hcg.util.GameContext;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes7.dex */
public class CppCallJava {
    public static String ASYNC_GAID;
    private static SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");

    public static void getVideoThumbnailPath(String str) {
    }

    public static void initAdjustConfig(String str, String str2, String str3, String str4, String str5) {
    }

    public static void sendAdjustStatistic(String str, String str2, String str3) {
    }

    public static String getGaid() {
        String str;
        String str2;
        if (!StringUtils.isEmpty(ASYNC_GAID)) {
            str = ASYNC_GAID;
        } else {
            str = "";
            if (StringUtils.isEmpty("")) {
                if (!IF.isPrivacyAgreed) {
                    str2 = "";
                } else {
                    str2 = IF.ANDROID_ID;
                }
                if (!StringUtils.isEmpty(str2)) {
                    str = str2;
                }
            }
        }
        Log.d(DebugLog.GAME_TAG, "the final gaid = " + str);
        return str;
    }

    public static void gotoMarket(String str) {
        try {
            GameContext.getActivityInstance().startActivity(new Intent("android.intent.action.VIEW", Uri.parse(str)));
        } catch (Exception unused) {
        }
    }

    public static void sendMail(final String str, final String str2, final String str3) {
        GameContext.getActivityInstance().runOnUiThread(new Runnable() { // from class: org.cocos2dx.ext.CppCallJava.1
            @Override // java.lang.Runnable
            public void run() {
                try {
                    Intent intent = new Intent("android.intent.action.SENDTO");
                    intent.setType("plain/text");
                    intent.setData(Uri.parse(MailTo.MAILTO_SCHEME + str));
                    intent.putExtra("android.intent.extra.SUBJECT", str2);
                    intent.putExtra("android.intent.extra.TEXT", str3);
                    GameContext.getActivityInstance().startActivity(intent);
                } catch (ActivityNotFoundException unused) {
                }
            }
        });
    }

    public static String getPublishChannel() {
        return GameContext.getGamePublisher().getPublishChannel();
    }

    public static String getLoginedInfo_Platform(int i) {
        if (i == 0) {
            try {
                return IF.getInstance().getGoogleLoginInfo();
            } catch (Exception unused) {
            }
        } else if (i == 1) {
            return "";
        }
        return new JSONObject().toString();
    }

    public static void login_Platform(int i) {
        if (i == 0) {
            GameContext.getGameInstance().runOnUiThread(new Runnable() { // from class: org.cocos2dx.ext.CppCallJava.2
                @Override // java.lang.Runnable
                public void run() {
                    try {
                        GameContext.getGameInstance().doGoogleSignIn();
                    } catch (IllegalStateException e) {
                        e.printStackTrace();
                    }
                }
            });
        }
    }

    public static void logout_Platform(int i) {
        if (i == 0) {
            try {
                IF.getInstance().doGoogleSignOut();
            } catch (IllegalStateException e) {
                e.printStackTrace();
            }
        }
    }

    public static boolean isAvailable_Platform(int i) {
        if (i != 0) {
            return false;
        }
        try {
            return IF.getInstance().isGooglePlayServicesAvailable();
        } catch (IllegalStateException e) {
            e.printStackTrace();
            return false;
        }
    }

    public static boolean isJueFengLoginType() {
        return GameContext.getGamePublisher().isJueFengLoginType();
    }

    public static boolean isConnected_Platform(int i) {
        if (i != 0) {
            return false;
        }
        try {
            return IF.getInstance().isGoogleSignedIn();
        } catch (IllegalStateException e) {
            e.printStackTrace();
            return false;
        }
    }

    public static void onUploadPhoto(int i, int i2, int i3) {
        try {
            if (i2 == 0) {
                IF.getInstance().showPicturePicker1(i, i3);
            } else if (i2 != 1) {
            } else {
                IF.getInstance().showPicturePicker2(i, i3);
            }
        } catch (Exception unused) {
        }
    }

    public static void onUploadVideo(int i, int i2) {
        try {
            IF.getInstance().showVideoPicker(i, i2);
        } catch (Exception unused) {
        }
    }

    public static String getSDcardPath() {
        String str;
        String str2 = "";
        if (CommonUtil.isAvaiableSDcard()) {
            try {
                File file = new File(CommonUtil.getSDcardPath() + File.separator + "data" + File.separator + "data" + File.separator + GameContext.getActivityInstance().getPackageName() + File.separator + "head");
                if (!file.exists() || !file.isDirectory()) {
                    if (file.mkdirs()) {
                        str = file.getAbsolutePath() + File.separator;
                    } else {
                        str = CommonUtil.getSDcardPath() + File.separator;
                    }
                } else {
                    str = file.getAbsolutePath() + File.separator;
                }
                str2 = str;
                File file2 = new File(str2 + File.separator + ".nomedia");
                if (!file2.exists() || !file2.isDirectory()) {
                    file2.mkdirs();
                }
            } catch (Exception unused) {
            }
        }
        return str2;
    }

    public static String getSDcardConfigPath() {
        String str;
        if (!CommonUtil.isAvaiableSDcard()) {
            return "";
        }
        try {
            String sDcardPath = CommonUtil.getSDcardPath();
            String packageName = "unkown";
            if (GameContext.getActivityInstance() != null) {
                packageName = GameContext.getActivityInstance().getPackageName();
            }
            File file = new File(sDcardPath + File.separator + "data" + File.separator + "data" + File.separator + packageName + File.separator + "config");
            if (!file.exists() || !file.isDirectory()) {
                if (file.mkdirs()) {
                    str = file.getAbsolutePath() + File.separator;
                } else {
                    str = CommonUtil.getSDcardPath() + File.separator;
                }
            } else {
                str = file.getAbsolutePath() + File.separator;
            }
            return str;
        } catch (Exception unused) {
            return "";
        }
    }

    public static void triggerEventLoginComplete(String str, String str2, String str3, String str4) {
        GameContext.getGamePublisher().triggerEventLoginComplete(str, str2, str3, str4);
    }

    public static void onFuncOnComplete(boolean z) {
        GameContext.getGamePublisher().onFuncOnComplete(z);
    }

    public static void triggerEventCompletedRegistration() {
        GameContext.getGamePublisher().triggerEventCompletedRegistration();
    }

    public static void triggerEventCompletedTutorial() {
        GameContext.getGamePublisher().triggerEventCompletedTutorial();
    }

    public static void triggerEventAchievedLevel(int i) {
        GameContext.getGamePublisher().triggerEventAchievedLevel(i);
    }

    public static void triggerEventPromotion(String str, String str2) {
        GameContext.getGamePublisher().triggerEventPromotion(str, str2);
    }

    public static void triggerEventPromotionForAdwords(String str, boolean z) {
        GameContext.getGamePublisher().triggerEventPromotionForAdwords(str, z);
    }

    public static void triggerEventPurchaseInit(String str, String str2) {
        GameContext.getGamePublisher().triggerEventPurchaseInit(str, str2);
    }

    public static void triggerEventPurchase(String str, String str2, String str3, String str4) {
        GameContext.getGamePublisher().triggerEventPurchase(str, str2, str3, str4);
    }

    public static void triggerEventGuide(String str) {
        GameContext.getGamePublisher().triggerEventGuide(str);
    }

    public static void doPlatformLoading() {
        GameContext.getGamePublisher().doPlatformLoading();
    }

    public static void doPlatformLogin() {
        GameContext.getGamePublisher().doPlatformLogin();
    }

    public static boolean needPlatformQuit() {
        return GameContext.getGamePublisher().needPlatformQuit();
    }

    public static void doPlatformQuit() {
        GameContext.getGamePublisher().doPlatformQuit();
    }

    public static void releaseChannelRsc() {
        GameContext.getGamePublisher().releaseChannelRsc();
    }

    public static void loginSNS(String str) {
        GameContext.getGamePublisher().loginSNS(str);
    }

    public static void logoutSNS(String str) {
        GameContext.getGamePublisher().logoutSNS(str);
    }

    public static void doPay(PayItemData payItemData) {
        GameContext.getGamePublisher().doPay(payItemData);
    }

    public static void payClicked(String str, String str2, String str3, String str4, String str5, boolean z, String str6, String str7) {
        GameContext.getGamePublisher().payClicked(str, str2, str3, str4, str5, z, str6, str7);
    }

    public static void payClickedToUser(String str, String str2, String str3, String str4, String str5) {
        GameContext.getGamePublisher().payClickedToUser(str, str2, str3, str4, str5);
    }

    public static void payClickedCheck(String str, String str2, String str3, String str4, String str5, boolean z) {
        GameContext.getGamePublisher().payClickedCheck(str, str2, str3, str4, str5, z);
    }

    public static void payClickedToUserCheck(String str, String str2, String str3, String str4, String str5) {
        GameContext.getGamePublisher().payClickedToUserCheck(str, str2, str3, str4, str5);
    }

    public static void TestWeb(String str, String str2, String str3, String str4, String str5, boolean z) {
        if (StringUtils.isBlank(str4)) {
            GameContext.getGameInstance().showToast("Error, please try again later");
            Native.nativeAndroidPaymentFail();
            return;
        }
        PayItemData payItemData = new PayItemData();
        if (z) {
            Log.e("COK_payClicked:", "tran_switch");
            payItemData.setTranId(str5);
        }
        payItemData.setItemId(str2);
        payItemData.setUserId(str4);
        System.out.println("paytest:" + str + payItemData.getOrderId());
        Intent intent = new Intent();
        intent.setAction("android.intent.action.VIEW");
        intent.setData(Uri.parse(str + payItemData.getOrderId()));
        IF.getInstance().startActivity(intent);
    }

    public static Object invokeMethod(Object obj, Class cls, String str, Object[] objArr) throws Exception {
        Class<?>[] clsArr = new Class[objArr.length];
        int length = objArr.length;
        for (int i = 0; i < length; i++) {
            clsArr[i] = objArr[i].getClass();
        }
        Method method = cls.getMethod(str, clsArr);
        method.setAccessible(true);
        return method.invoke(obj, objArr);
    }

    public static void testpayClicked(String str) {
        IF.getInstance().runOnUiThread(new Runnable() { // from class: org.cocos2dx.ext.CppCallJava.3
            @Override // java.lang.Runnable
            public void run() {
            }
        });
    }

    public static void trackEvent(String str) {
        GameContext.getGamePublisher().trackEvent(str);
    }

    public static void trackEventWithParams(String str, String str2) {
        GameContext.getGamePublisher().trackEventWithParams(str, str2);
    }

    public static void reportWithConversionIdForAdwords(String str, String str2, String str3, boolean z, String str4) {
        GameContext.getGamePublisher().reportWithConversionIdForAdwords(str, str2, str3, z, str4);
    }

    public static String getPaymentCurrencyCode(String str) {
        return GameContext.getGamePublisher().getPaymentCurrencyCode(str);
    }

    public static void onConsumeCallback(String str, int i) {
        GameContext.getGamePublisher().onConsumeCallback(str, i);
    }

    public static void queryHistoryPurchase() {
        GameContext.getGamePublisher().queryHistoryPurchase();
    }

    public static void openNaverCafe() {
        GameContext.getGamePublisher().openNaverCafe();
    }

    public static void updateLanguage(String str) {
        LanguageAdaptation.updateLanguage(GameContext.getActivityInstance().getApplication(), str);
    }

    public static void doChannelSwitchAccount() {
        GameContext.getGamePublisher().doChannelSwitchAccount();
    }

    public static void doResetLoginProccess() {
        GameContext.getGamePublisher().doResetLoginProccess();
    }

    public static void onScreenShot(String str) {
        GameContext.getGamePublisher().onScreenShot(str);
    }

    public static void shareWeibo(String str, String str2, boolean z) {
        try {
            ShareManager.getWeiBoShare().shareMessage(str, str2);
        } catch (Exception unused) {
        }
    }

    public static void shareWeixin(String str, String str2, int i) {
        try {
            WeixinUtil.sendMessageToWeixin(str, str2, i);
        } catch (Exception unused) {
        }
    }

    public static void shareHtmlWeiXin(String str, String str2, String str3, int i) {
        try {
            WeixinUtil.shareHtmlWeiXin(str, str2, str3, i);
        } catch (Exception unused) {
        }
    }

    public static void shareVK(String str, String str2, String str3) {
        try {
            VkShareUtil.shareVK(str, str2, str3);
        } catch (Exception unused) {
        }
    }

    public static void shareTwitter(String str, String str2, String str3, int i) {
        try {
            ShareManager.getTwitterShare().share(new ShareContent(6, str, str3, str2));
        } catch (Exception unused) {
        }
    }

    public static void initBi(HashMap<String, Object> map) {
        IF.getInstance().initBi(map);
    }

    public static void updateGameBiInfo(HashMap<String, String> map) {
        IF.getInstance().updateGameBiInfo(map);
    }

    public static void sendBiEvent(String str, HashMap<String, String> map) {
        IF.getInstance().sendBiEvent(str, map);
    }

    public static void initAihelp(boolean z) {
        IF.getInstance().initAiHelp(z);
    }

    public static void requestNotificationPermission() {
        IF.getInstance().requestNotificationPermission();
    }

    public static int getSafetyTopHeight() {
        return IF.getInstance().getSafetyTopHeight();
    }

    public static void initCasherSDK(int i, int i2, String str, String str2) {
        GameContext.getGamePublisher().initCasherSDK(i, i2, str, str2);
    }

    public static void useElexInGamePay(String str, String str2, String str3, String str4, String str5) {
        GameContext.getGamePublisher().useElexInGamePay(str, str2, str3, str4, str5);
    }

    public static void setGameSwitch(HashMap<String, String> map) {
        for (Map.Entry<String, String> entry : map.entrySet()) {
            Log.d("SwitchTest", "key：" + entry.getKey() + " value:" + entry.getValue());
        }
        GameSwitchManager.setmGameSwitch(map);
        GameContext.getGamePublisher().onGameSwitchInitFinished();
        ElvaChatServiceHelper.setSobotEnabled(GameSwitchManager.isEnable(GameSwitchConstants.SOBOT_ENABLE));
    }

    public static void reCheckLocalOrders() {
        GameContext.getGamePublisher().reCheckLocalOrders();
    }

    public static void openTengXunWenJuan(String str, String str2, String str3, String str4, String str5) {
        if (IF.getContext() == null) {
            Log.d("CppCallJava", "openTengXunWenJuan failed:context is null");
            return;
        }
        Bundle bundle = new Bundle();
        bundle.putString("appid", str);
        bundle.putString("roleid", str2);
        bundle.putString("surveyid", str3);
        bundle.putString("actiontype", "tencentSurvey");
        WebViewActivity.showActivityWithType(IF.getContext(), buildSurveyUrl(str, str2, str3, str4, str5), bundle);
    }

    /* JADX WARN: Removed duplicated region for block: B:27:0x006f  */
    /* JADX WARN: Removed duplicated region for block: B:28:0x0071  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private static java.lang.String buildSurveyUrl(java.lang.String r3, java.lang.String r4, java.lang.String r5, java.lang.String r6, java.lang.String r7) {
        /*
            boolean r5 = android.text.TextUtils.isEmpty(r7)
            if (r5 == 0) goto La
            java.lang.String r7 = com.bi.demo.utils.AppUtils.getSystemLanguage()
        La:
            java.lang.String r5 = "_"
            java.lang.String r0 = "-"
            java.lang.String r5 = r7.replace(r5, r0)
            java.lang.String r7 = "zh-hk"
            boolean r7 = r5.equalsIgnoreCase(r7)
            java.lang.String r1 = "zht"
            if (r7 != 0) goto L71
            java.lang.String r7 = "zh-mo"
            boolean r7 = r5.equalsIgnoreCase(r7)
            if (r7 != 0) goto L71
            java.lang.String r7 = "zh-tw"
            boolean r7 = r5.equalsIgnoreCase(r7)
            if (r7 != 0) goto L71
            java.lang.String r7 = "zh-hant"
            boolean r7 = r5.equalsIgnoreCase(r7)
            if (r7 == 0) goto L35
            goto L71
        L35:
            java.lang.String r7 = "zh-cn"
            boolean r7 = r5.equalsIgnoreCase(r7)
            java.lang.String r2 = "zhs"
            if (r7 != 0) goto L6f
            java.lang.String r7 = "zh-hans"
            boolean r7 = r5.equalsIgnoreCase(r7)
            if (r7 == 0) goto L48
            goto L6f
        L48:
            java.lang.String r7 = "zh"
            boolean r7 = r7.equals(r5)
            if (r7 == 0) goto L61
            java.util.Locale r5 = java.util.Locale.getDefault()
            java.lang.String r5 = r5.getScript()
            java.lang.String r7 = "Hant"
            boolean r5 = r7.equals(r5)
            if (r5 == 0) goto L6f
            goto L71
        L61:
            boolean r7 = r5.contains(r0)
            if (r7 == 0) goto L72
            java.lang.String[] r5 = r5.split(r0)
            r7 = 0
            r5 = r5[r7]
            goto L72
        L6f:
            r5 = r2
            goto L72
        L71:
            r5 = r1
        L72:
            java.lang.StringBuilder r7 = new java.lang.StringBuilder
            r7.<init>(r6)
            java.lang.String r0 = "?"
            boolean r6 = r6.endsWith(r0)
            if (r6 != 0) goto L82
            r7.append(r0)
        L82:
            java.lang.String r6 = "wj_lang="
            r7.append(r6)
            r7.append(r5)
            boolean r6 = android.text.TextUtils.isEmpty(r3)
            if (r6 != 0) goto L98
            java.lang.String r6 = "&wj_lang="
            r7.append(r6)
            r7.append(r5)
        L98:
            boolean r5 = android.text.TextUtils.isEmpty(r3)
            if (r5 != 0) goto La6
            java.lang.String r5 = "&appid="
            r7.append(r5)
            r7.append(r3)
        La6:
            boolean r3 = android.text.TextUtils.isEmpty(r4)
            if (r3 != 0) goto Lb4
            java.lang.String r3 = "&roleid="
            r7.append(r3)
            r7.append(r4)
        Lb4:
            java.lang.String r3 = r7.toString()
            return r3
        */
        throw new UnsupportedOperationException("Method not decompiled: org.cocos2dx.ext.CppCallJava.buildSurveyUrl(java.lang.String, java.lang.String, java.lang.String, java.lang.String, java.lang.String):java.lang.String");
    }
}
