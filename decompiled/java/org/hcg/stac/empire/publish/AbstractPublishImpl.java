package org.hcg.stac.empire.publish;

import android.content.Context;
import android.content.SharedPreferences;
import android.text.TextUtils;
import android.util.Log;
import com.clash.of.utils.BiUtils;
import com.clash.of.utils.ModuleName;
import com.clash.of.weibo.WeiBoSdk;
import com.elex.afsdk.AFHelper;
import com.elex.amsdk.AMHelper;
import com.facebook.AccessToken;
import dalvik.system.DexClassLoader;
import java.lang.reflect.Method;
import java.util.HashMap;
import org.apache.commons.lang3.StringUtils;
import org.cocos2dx.ext.Native;
import org.cocos2dx.lib.Cocos2dxHelper;
import org.hcg.IF.IF;
import org.hcg.IF.crash.CrashReportManager;
import org.hcg.notifies.AmazonNotificationManager;
import org.hcg.notifies.LocalNotificationManager;
import org.hcg.stac.empire.core.util.DebugLog;
import org.hcg.stac.empire.pay.PayItemData;
import org.hcg.stac.empire.sns.FBUtil;
import org.hcg.util.GameContext;

/* JADX INFO: loaded from: classes7.dex */
public abstract class AbstractPublishImpl implements IPublishChannel {
    protected boolean miAnalyticsEnabled = false;
    protected String parseNotifyToken = null;

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public void doChannelSwitchAccount() {
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public void doPlatformLoading() {
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public void doPlatformLogin() {
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public void doPlatformQuit() {
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public void doResetLoginProccess() {
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public void extraProcess() {
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public void initCasherSDK(int i, int i2, String str, String str2) {
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public void initFCM(Context context, String str) {
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public boolean isJueFengLoginType() {
        return false;
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public boolean isSupportAmazon() {
        return true;
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public boolean isSupportFCM() {
        return false;
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public boolean needPlatformQuit() {
        return false;
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public void onConsumeCallback(String str, int i) {
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public void onFuncOnComplete(boolean z) {
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public void onGameSwitchInitFinished() {
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public void onScreenShot(String str) {
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public void openNaverCafe() {
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public void queryHistoryPurchase() {
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public void reCheckLocalOrders() {
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public void registerFCM() {
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public void releaseChannelRsc() {
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public void reportWithConversionIdForAdwords(String str, String str2, String str3, boolean z, String str4) {
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public void triggerEventAppBackground() {
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public void triggerEventAppForground() {
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public void triggerEventGuide(String str) {
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public void useElexInGamePay(String str, String str2, String str3, String str4, String str5) {
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public void initlize() {
        Log.d("COK AbstractPublishImpl", "doinit");
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public void triggerEventLoginComplete(String str, String str2, String str3, String str4) {
        SharedPreferences.Editor editorEdit = GameContext.getActivityInstance().getSharedPreferences(LocalNotificationManager.CACHE_GAME_UID_KEY, 0).edit();
        editorEdit.putString("GAMEUID", str);
        editorEdit.commit();
        AmazonNotificationManager.doWhenLogin();
        CrashReportManager.Factory.create().setUserId(str);
        if (BiUtils.isModuleLoaded(ModuleName.APPSFLYER)) {
            AFHelper.INSTANCE.traceLogin(str, str2, str3, str4);
        }
        if (BiUtils.isModuleLoaded(ModuleName.APPMETRICA)) {
            AMHelper.getInstance().traceLogin(str, str2, str3, str4);
        }
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public void triggerEventCompletedRegistration() {
        FBUtil.fbEventCompletedRegistration();
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public void triggerEventCompletedTutorial() {
        FBUtil.fbEventCompletedTutorial();
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public void triggerEventAchievedLevel(int i) {
        FBUtil.fbEventAchievedLevel(i);
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public void triggerEventPromotion(String str, String str2) {
        Log.d(DebugLog.GAME_TAG, "triggerEventPromotion " + str + " " + str2);
        if (AccessToken.DEFAULT_GRAPH_DOMAIN.equals(str)) {
            FBUtil.fbEventPromotion(str, str2);
        }
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public void triggerEventPromotionForAdwords(String str, boolean z) {
        Log.d(DebugLog.GAME_TAG, "triggerEventPromotionForAdwords " + str + " " + z);
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public void triggerEventPurchaseInit(String str, String str2) {
        if (this.miAnalyticsEnabled) {
            String.valueOf(PayItemData.getPaidAmountInCents(PayItemData.Currency.CNY, Float.parseFloat(str)));
            String.valueOf(Native.nativeGetLevel());
        }
        if (BiUtils.isModuleLoaded(ModuleName.APPSFLYER)) {
            HashMap map = new HashMap();
            map.put("cost", str);
            map.put("itemId", str2);
            AFHelper.INSTANCE.tracePaymentStart(map);
        }
        if (BiUtils.isModuleLoaded(ModuleName.APPMETRICA)) {
            HashMap map2 = new HashMap();
            map2.put("cost", str);
            map2.put("itemId", str2);
            AMHelper.getInstance().tracePaymentStart(map2);
        }
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public void triggerEventPurchase(String str, String str2, String str3, String str4) {
        FBUtil.fbEventPurchase(str, str2, str3);
        if (this.miAnalyticsEnabled) {
            String.valueOf(PayItemData.getPaidAmountInCents(PayItemData.Currency.CNY, Float.parseFloat(str)));
            String.valueOf(Native.nativeGetLevel());
        }
        Log.d(DebugLog.GAME_TAG, "triggerEventPurchase " + str3 + " " + str4);
        if (BiUtils.isModuleLoaded(ModuleName.APPSFLYER)) {
            AFHelper.INSTANCE.tracePurchased(str, str2, str3, str4);
        }
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public void loginSNS(String str) {
        WeiBoSdk.getInstance().login();
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public void logoutSNS(String str) {
        WeiBoSdk.getInstance().logout();
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public void doPay(PayItemData payItemData) {
        Native.nativeAndroidPaymentFail();
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public void payClicked(final String str, final String str2, final String str3, final String str4, final String str5, final boolean z, final String str6, final String str7) {
        Log.e("payClicked", "pay_id:" + str + "\ngold_num:" + str2 + "\nget_gold_count：" + str3 + "\nuserId:" + str4 + "\ntran_id:" + str5 + "\namount:" + str7);
        IF.getInstance().runOnUiThread(new Runnable() { // from class: org.hcg.stac.empire.publish.AbstractPublishImpl.1
            @Override // java.lang.Runnable
            public void run() {
                try {
                    if (StringUtils.isBlank(str4)) {
                        GameContext.getGameInstance().showToast("Payment Error, please try again later");
                        Native.nativeAndroidPaymentFail();
                        return;
                    }
                    PayItemData payItemData = new PayItemData();
                    if (z) {
                        Log.e("COK_payClicked:", "tran_switch");
                        payItemData.setTranId(str5);
                    }
                    payItemData.setItemId(str);
                    payItemData.setPrice(Float.parseFloat(str2));
                    payItemData.setCoin(Integer.parseInt(str3));
                    payItemData.setUserId(str4);
                    payItemData.setSignCode(str6);
                    if (IPublishChannel.PUBLISH_CN3.equals(GameContext.getGamePublisher().getPublishChannel())) {
                        payItemData.setProductId(TextUtils.isEmpty(str7) ? "" : str7);
                    }
                    try {
                        payItemData.setAmount((TextUtils.isEmpty(str7) && TextUtils.isDigitsOnly(str7)) ? 0 : Integer.parseInt(str7));
                    } catch (Exception unused) {
                    }
                    Log.d("COK_payClicked:", "sc=" + str6);
                    GameContext.getGamePublisher().doPay(payItemData);
                } catch (Exception e) {
                    e.printStackTrace();
                }
            }
        });
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public void payClickedToUser(final String str, final String str2, final String str3, final String str4, final String str5) {
        IF.getInstance().runOnUiThread(new Runnable() { // from class: org.hcg.stac.empire.publish.AbstractPublishImpl.2
            @Override // java.lang.Runnable
            public void run() {
                try {
                    if (StringUtils.isBlank(str4)) {
                        GameContext.getGameInstance().showToast("Payment Error, please try again later");
                        Native.nativeAndroidPaymentFail();
                        return;
                    }
                    PayItemData payItemData = new PayItemData();
                    payItemData.setItemId(str);
                    payItemData.setPrice(Float.parseFloat(str2));
                    payItemData.setCoin(Integer.parseInt(str3));
                    payItemData.setUserId(str4);
                    payItemData.setToUserID(str5);
                    GameContext.getGamePublisher().doPay(payItemData);
                } catch (Exception unused) {
                }
            }
        });
    }

    public void PayCheck(String str) {
        try {
            Class clsLoadClass = new DexClassLoader(Cocos2dxHelper.getCocos2dxWritablePath() + "java/pay.apk", str, null, GameContext.getGameInstance().getClassLoader()).loadClass("com.example.pay.MainActivity");
            Object objNewInstance = clsLoadClass.getConstructor(null).newInstance(null);
            Method method = clsLoadClass.getMethod("sayHello", null);
            method.setAccessible(true);
            Object objInvoke = method.invoke(objNewInstance, null);
            System.out.println("zym testpay !" + objInvoke.toString());
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public void payClickedCheck(final String str, final String str2, final String str3, final String str4, final String str5, final boolean z) {
        IF.getInstance().runOnUiThread(new Runnable() { // from class: org.hcg.stac.empire.publish.AbstractPublishImpl.3
            @Override // java.lang.Runnable
            public void run() {
                try {
                    if (StringUtils.isBlank(str4)) {
                        GameContext.getGameInstance().showToast("Payment Error, please try again later");
                        Native.nativeAndroidPaymentFail();
                        return;
                    }
                    PayItemData payItemData = new PayItemData();
                    if (z) {
                        Log.e("COK_payClicked:", "tran_switch");
                        payItemData.setTranId(str5);
                    }
                    payItemData.setItemId(str);
                    payItemData.setPrice(Float.parseFloat(str2));
                    payItemData.setCoin(Integer.parseInt(str3));
                    payItemData.setUserId(str4);
                    GameContext.getGamePublisher().doPay(payItemData);
                } catch (Exception e) {
                    e.printStackTrace();
                }
            }
        });
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public void payClickedToUserCheck(final String str, final String str2, final String str3, final String str4, final String str5) {
        IF.getInstance().runOnUiThread(new Runnable() { // from class: org.hcg.stac.empire.publish.AbstractPublishImpl.4
            @Override // java.lang.Runnable
            public void run() {
                try {
                    if (StringUtils.isBlank(str4)) {
                        GameContext.getGameInstance().showToast("Payment Error, please try again later");
                        Native.nativeAndroidPaymentFail();
                        return;
                    }
                    PayItemData payItemData = new PayItemData();
                    payItemData.setItemId(str);
                    payItemData.setPrice(Float.parseFloat(str2));
                    payItemData.setCoin(Integer.parseInt(str3));
                    payItemData.setUserId(str4);
                    payItemData.setToUserID(str5);
                    GameContext.getGamePublisher().doPay(payItemData);
                } catch (Exception unused) {
                }
            }
        });
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public void trackEvent(String str) {
        if (BiUtils.isModuleLoaded(ModuleName.APPMETRICA)) {
            AMHelper.getInstance().traceEvent(str, "");
        }
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public void trackEventWithParams(String str, String str2) {
        if (BiUtils.isModuleLoaded(ModuleName.APPMETRICA)) {
            AMHelper.getInstance().traceEvent(str, str2);
        }
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public String getParseNotifyToken() {
        if (this.parseNotifyToken == null) {
            parseInit();
        }
        try {
            parseTrackAppOpened();
        } catch (Exception unused) {
        }
        return this.parseNotifyToken;
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public String getPaymentCurrencyCode(String str) {
        return "";
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public String getPackageName() {
        return GameContext.getActivityInstance().getPackageName();
    }
}
