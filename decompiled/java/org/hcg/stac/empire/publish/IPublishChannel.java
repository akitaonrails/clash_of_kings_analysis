package org.hcg.stac.empire.publish;

import android.content.Context;
import org.hcg.stac.empire.pay.PayItemData;

/* JADX INFO: loaded from: classes7.dex */
public interface IPublishChannel {
    public static final String PUBLISH = "common";
    public static final String PUBLISH_337 = "cn_337";
    public static final String PUBLISH_360 = "cn_360";
    public static final String PUBLISH_ABC = "cn_abc";
    public static final String PUBLISH_AMAZON = "amazon";
    public static final String PUBLISH_AU = "au";
    public static final String PUBLISH_BAIDU = "cn_baidu";
    public static final String PUBLISH_BETA = "beta";
    public static final String PUBLISH_BLUEMOBILE = "bluemobile";
    public static final String PUBLISH_CAFEBAZAAR = "cafebazaar";
    public static final String PUBLISH_CAKE = "cake";
    public static final String PUBLISH_CN1 = "cn1";
    public static final String PUBLISH_CN2 = "cn2";
    public static final String PUBLISH_CN3 = "cn3";
    public static final String PUBLISH_ELEX337 = "elex337";
    public static final String PUBLISH_ELEXTECH = "elextech";
    public static final String PUBLISH_GASH = "gash";
    public static final String PUBLISH_GLOBAL = "market_global";
    public static final String PUBLISH_GLOBAL2 = "market_global2";
    public static final String PUBLISH_GLOBAL_SAMSUNG = "samsung_global";
    public static final String PUBLISH_GOODGAMES = "goodgames";
    public static final String PUBLISH_GREEN = "green";
    public static final String PUBLISH_HONGSHOUZHI = "cn_hsz";
    public static final String PUBLISH_HUAWEI_GLOBAL = "huawei_global";
    public static final String PUBLISH_MI = "cn_mi";
    public static final String PUBLISH_MIGAME = "cn_mgame";
    public static final String PUBLISH_MIHY = "cn_mihy";
    public static final String PUBLISH_MOL = "mol";
    public static final String PUBLISH_MYCARD = "mycard";
    public static final String PUBLISH_NSTORE = "nstore";
    public static final String PUBLISH_OVERSEA = "oversea_gm";
    public static final String PUBLISH_OVERSEA_OPPO = "oppo_gm";
    public static final String PUBLISH_OVERSEA_VIVO = "vivo_gm";
    public static final String PUBLISH_OVERSEA_XIAOMI = "mi_gm";
    public static final String PUBLISH_TENCENT = "tencent";
    public static final String PUBLISH_TSTORE = "tstore";
    public static final String PUBLISH_UC = "cn_uc";
    public static final String PUBLISH_XG = "cn_";

    void doChannelSwitchAccount();

    void doPay(PayItemData payItemData);

    void doPlatformLoading();

    void doPlatformLogin();

    void doPlatformQuit();

    void doResetLoginProccess();

    void extraProcess();

    String getPackageName();

    String getParseNotifyToken();

    String getPaymentCurrencyCode(String str);

    String getPublishChannel();

    void initCasherSDK(int i, int i2, String str, String str2);

    void initFCM(Context context, String str);

    void initlize();

    boolean isJueFengLoginType();

    boolean isSupportAmazon();

    boolean isSupportFCM();

    void loginSNS(String str);

    void logoutSNS(String str);

    boolean needPlatformQuit();

    void onConsumeCallback(String str, int i);

    void onFuncOnComplete(boolean z);

    void onGameSwitchInitFinished();

    void onScreenShot(String str);

    void openNaverCafe();

    void parseInit();

    void parseTrackAppOpened();

    void payClicked(String str, String str2, String str3, String str4, String str5, boolean z, String str6, String str7);

    void payClickedCheck(String str, String str2, String str3, String str4, String str5, boolean z);

    void payClickedToUser(String str, String str2, String str3, String str4, String str5);

    void payClickedToUserCheck(String str, String str2, String str3, String str4, String str5);

    void queryHistoryPurchase();

    void reCheckLocalOrders();

    void registerFCM();

    void releaseChannelRsc();

    void reportWithConversionIdForAdwords(String str, String str2, String str3, boolean z, String str4);

    void trackEvent(String str);

    void trackEventWithParams(String str, String str2);

    void triggerEventAchievedLevel(int i);

    void triggerEventAppBackground();

    void triggerEventAppForground();

    void triggerEventCompletedRegistration();

    void triggerEventCompletedTutorial();

    void triggerEventGuide(String str);

    void triggerEventLoginComplete(String str, String str2, String str3, String str4);

    void triggerEventPromotion(String str, String str2);

    void triggerEventPromotionForAdwords(String str, boolean z);

    void triggerEventPurchase(String str, String str2, String str3, String str4);

    void triggerEventPurchaseInit(String str, String str2);

    void useElexInGamePay(String str, String str2, String str3, String str4, String str5);
}
