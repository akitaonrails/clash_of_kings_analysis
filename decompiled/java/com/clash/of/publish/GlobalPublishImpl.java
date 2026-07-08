package com.clash.of.publish;

import android.content.Context;
import android.os.Handler;
import android.os.Looper;
import android.util.Log;
import com.clash.of.kings.EmpireActivity;
import com.clash.of.kings.EmpireApplication;
import com.google.ads.conversiontracking.AdWordsConversionReporter;
import com.hcg.catappultpaysdk.CatappultPayApplication;
import com.hcg.cok.fcm.FcmPush;
import com.naver.glink.android.sdk.Glink;
import com.parse.ParseAnalytics;
import com.parse.ParseInstallation;
import com.vk.api.sdk.VK;
import com.vk.api.sdk.auth.VKScope;
import java.io.File;
import java.util.ArrayList;
import java.util.HashMap;
import org.cocos2dx.ext.GameSwitchConstants;
import org.cocos2dx.ext.GameSwitchManager;
import org.cocos2dx.ext.Native;
import org.hcg.IF.IF;
import org.hcg.IF.SDKConfig;
import org.hcg.stac.empire.core.util.DebugLog;
import org.hcg.stac.empire.publish.AbstractPublishImpl;
import org.hcg.stac.empire.publish.IPublishChannel;
import org.hcg.util.Constants;
import org.hcg.util.GameContext;

/* JADX INFO: loaded from: classes.dex */
public class GlobalPublishImpl extends AbstractPublishImpl {
    private HashMap<String, String> m_hashMapGuide = new HashMap<>();
    private boolean mIsInitGink = false;

    @Override // org.hcg.stac.empire.publish.AbstractPublishImpl, org.hcg.stac.empire.publish.IPublishChannel
    public void initlize() {
        super.initlize();
        this.m_hashMapGuide.put("3401101", "guide_Deliver_Letters_Start");
        this.m_hashMapGuide.put("3401102", "guide_Deliver_Letters_End");
        this.m_hashMapGuide.put("3030201", "guide_Click_IntoWorld_Start");
        this.m_hashMapGuide.put("3030202", "guide_Click_IntoWorld_End");
        this.m_hashMapGuide.put("3405101", "guide_Click_Monster_Start");
        this.m_hashMapGuide.put("3405102", "guide_Click_Monster_End");
        this.m_hashMapGuide.put("3405201", "guide_Click_ATTMonster_Start");
        this.m_hashMapGuide.put("3405202", "guide_Click_ATTMonster_End");
        this.m_hashMapGuide.put("3405301", "guide_Click_Setout_ATT_Start");
        this.m_hashMapGuide.put("3405302", "guide_Click_Setout_ATT_End");
        this.m_hashMapGuide.put("3405601", "guide_Click_BackCity_Start");
        this.m_hashMapGuide.put("3405602", "guide_Click_BackCity_End");
        this.m_hashMapGuide.put("3405901", "guide_Click_PrepareUp_Start");
        this.m_hashMapGuide.put("3405902", "guide_Click_PrepareUp_End");
        this.m_hashMapGuide.put("3406001", "guide_Click_Upgrade_Start");
        this.m_hashMapGuide.put("3406002", "guide_Click_Upgrade_End");
        this.m_hashMapGuide.put("3406301", "guide_Click_WorldForDEF_Start");
        this.m_hashMapGuide.put("3406302", "guide_Click_WorldForDEF_End");
        this.m_hashMapGuide.put("3406701", "guide_Click_BackForDEF_Start");
        this.m_hashMapGuide.put("3406702", "guide_Click_BackForDEF_End");
        this.m_hashMapGuide.put("3407001", "guide_Click_FindWarfort_Start");
        this.m_hashMapGuide.put("3407002", "guide_Click_FindWarfort_End");
        this.m_hashMapGuide.put("3407101", "guide_Click_SelWarfort_Start");
        this.m_hashMapGuide.put("3407102", "guide_Click_SelWarfort_End");
        this.m_hashMapGuide.put("3407201", "guide_Click_BuiWarfort_Start");
        this.m_hashMapGuide.put("3407202", "guide_Click_BuiWarfort_End");
        this.m_hashMapGuide.put("3407601", "guide_Click_BuildTrap_Start");
        this.m_hashMapGuide.put("3407602", "guide_Click_BuildTrap_End");
        this.m_hashMapGuide.put("3407701", "guide_Click_MakeTrap_Start");
        this.m_hashMapGuide.put("3407702", "guide_Click_MakeTrap_End");
        this.m_hashMapGuide.put("3407901", "guide_Click_GetTrap_Start");
        this.m_hashMapGuide.put("3407902", "guide_Click_GetTrap_End");
        this.m_hashMapGuide.put("3408101", "guide_Click_World_DEgg_Start");
        this.m_hashMapGuide.put("3408102", "guide_Click_World_DEgg_End");
        this.m_hashMapGuide.put("3408501", "guide_Click_BackSeeDEgg_Start");
        this.m_hashMapGuide.put("3408502", "guide_Click_BackSeeDEgg_End");
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public String getPublishChannel() {
        return IPublishChannel.PUBLISH_GLOBAL;
    }

    @Override // org.hcg.stac.empire.publish.AbstractPublishImpl, org.hcg.stac.empire.publish.IPublishChannel
    public void triggerEventLoginComplete(String str, String str2, String str3, String str4) {
        super.triggerEventLoginComplete(str, str2, str3, str4);
        EmpireActivity.postFirebaseAnalyticsEvents("login_complete");
    }

    @Override // org.hcg.stac.empire.publish.AbstractPublishImpl, org.hcg.stac.empire.publish.IPublishChannel
    public void triggerEventCompletedRegistration() {
        super.triggerEventCompletedRegistration();
        AdWordsConversionReporter.reportWithConversionId(GameContext.getActivityInstance(), "868061169", "ePJdCIfc52sQ8Z_2nQM", "0.00", false);
        AdWordsConversionReporter.reportWithConversionId(GameContext.getActivityInstance(), "950451480", "RnmlCKCgwWwQmPqaxQM", "0.00", false);
    }

    @Override // org.hcg.stac.empire.publish.AbstractPublishImpl, org.hcg.stac.empire.publish.IPublishChannel
    public void triggerEventAchievedLevel(int i) {
        super.triggerEventAchievedLevel(i);
    }

    @Override // org.hcg.stac.empire.publish.AbstractPublishImpl, org.hcg.stac.empire.publish.IPublishChannel
    public void triggerEventPromotion(String str, String str2) {
        super.triggerEventPromotion(str, str2);
        if ("google".equals(str)) {
            AdWordsConversionReporter.reportWithConversionId(IF.getInstance().getApplicationContext(), "950451480", str2, "0.00", true);
        }
    }

    @Override // org.hcg.stac.empire.publish.AbstractPublishImpl, org.hcg.stac.empire.publish.IPublishChannel
    public void triggerEventPromotionForAdwords(String str, boolean z) {
        super.triggerEventPromotionForAdwords(str, z);
        AdWordsConversionReporter.reportWithConversionId(IF.getInstance().getApplicationContext(), "950451480", str, "0.00", z);
    }

    @Override // org.hcg.stac.empire.publish.AbstractPublishImpl, org.hcg.stac.empire.publish.IPublishChannel
    public void triggerEventPurchase(String str, String str2, String str3, String str4) {
        super.triggerEventPurchase(str, str2, str3, str4);
        Float.parseFloat(str);
        AdWordsConversionReporter.reportWithConversionId(IF.getInstance().getApplicationContext(), "950451480", "VYeNCKfCtF4QmPqaxQM", str, true);
        AdWordsConversionReporter.reportWithConversionId(IF.getInstance().getApplicationContext(), "868061169", "V1CZCJPGgGwQ8Z_2nQM", str, true);
        AdWordsConversionReporter.reportWithConversionId(IF.getInstance().getApplicationContext(), "922123225", "E3h0CJayr3QQ2ffZtwM", str, true);
        Native.nativePostEventLog("google_purchase", str);
    }

    @Override // org.hcg.stac.empire.publish.AbstractPublishImpl, org.hcg.stac.empire.publish.IPublishChannel
    public void queryHistoryPurchase() {
        Log.d(DebugLog.GAME_TAG, "COK queryPurchaseOrder start");
        IF.getInstance().runOnUiThread(new Runnable() { // from class: com.clash.of.publish.GlobalPublishImpl.1
            @Override // java.lang.Runnable
            public void run() {
                try {
                    if (IF.getInstance().m_payment != null) {
                        IF.getInstance().m_payment.queryPurchaseOrder();
                    }
                    Log.d(DebugLog.GAME_TAG, "COK queryPurchaseOrder finish");
                } catch (Exception e) {
                    e.printStackTrace();
                }
            }
        });
    }

    @Override // org.hcg.stac.empire.publish.AbstractPublishImpl, org.hcg.stac.empire.publish.IPublishChannel
    public void loginSNS(String str) {
        Log.d(DebugLog.GAME_TAG, "loginPlatform " + str);
        if (Constants.Platform.VK.equals(str)) {
            ArrayList arrayList = new ArrayList();
            arrayList.add(VKScope.FRIENDS);
            arrayList.add(VKScope.WALL);
            arrayList.add(VKScope.PHOTOS);
            VK.login(IF.getInstance(), arrayList);
            return;
        }
        if (Constants.Platform.VNTT.equals(str)) {
            VnttSDKManager.login(IF.getInstance());
        }
    }

    @Override // org.hcg.stac.empire.publish.AbstractPublishImpl, org.hcg.stac.empire.publish.IPublishChannel
    public void logoutSNS(String str) {
        Log.d(DebugLog.GAME_TAG, "logoutPlatform " + str);
        if (Constants.Platform.VK.equals(str)) {
            VK.logout();
        } else if (Constants.Platform.VNTT.equals(str)) {
            VnttSDKManager.logout();
        }
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public void parseInit() {
        try {
            ParseInstallation currentInstallation = ParseInstallation.getCurrentInstallation();
            this.parseNotifyToken = currentInstallation.getInstallationId();
            currentInstallation.saveInBackground();
        } catch (Exception e) {
            e.printStackTrace();
        } catch (Throwable th) {
            th.printStackTrace();
        }
    }

    @Override // org.hcg.stac.empire.publish.IPublishChannel
    public void parseTrackAppOpened() {
        ParseAnalytics.trackAppOpenedInBackground(GameContext.getActivityInstance().getIntent());
    }

    @Override // org.hcg.stac.empire.publish.AbstractPublishImpl, org.hcg.stac.empire.publish.IPublishChannel
    public void openNaverCafe() {
        Log.d(DebugLog.GAME_TAG, "openNaverCafe");
        if (!this.mIsInitGink) {
            Glink.init(IF.getInstance(), SDKConfig.APP_CLIENT_ID_NAVER, SDKConfig.APP_CLIENT_SECRET_NAVER, SDKConfig.APP_ID_NAVER);
            Glink.setOnWidgetScreenshotClickListener(new Glink.OnWidgetScreenshotClickListener() { // from class: com.clash.of.publish.GlobalPublishImpl.2
                @Override // com.naver.glink.android.sdk.Glink.OnWidgetScreenshotClickListener
                public void onScreenshotClick() {
                    IF.getInstance().runOnGLThread(new Runnable() { // from class: com.clash.of.publish.GlobalPublishImpl.2.1
                        @Override // java.lang.Runnable
                        public void run() {
                            try {
                                Native.nativePostScreenShotMsg();
                            } catch (Exception e) {
                                e.printStackTrace();
                            }
                        }
                    });
                }
            });
            this.mIsInitGink = true;
        }
        Glink.startHome(IF.getInstance());
    }

    @Override // org.hcg.stac.empire.publish.AbstractPublishImpl, org.hcg.stac.empire.publish.IPublishChannel
    public void triggerEventGuide(String str) {
        Log.d(DebugLog.GAME_TAG, "triggerEventGuide " + str);
        super.triggerEventGuide(str);
        if (this.m_hashMapGuide.containsKey(str)) {
            String str2 = this.m_hashMapGuide.get(str);
            EmpireActivity.postFirebaseAnalyticsEvents(str2);
            Log.d(DebugLog.GAME_TAG, "triggerEventGuide ok " + str2);
        }
    }

    @Override // org.hcg.stac.empire.publish.AbstractPublishImpl, org.hcg.stac.empire.publish.IPublishChannel
    public void onScreenShot(String str) {
        Log.d(DebugLog.GAME_TAG, "onScreenShot");
        if (!this.mIsInitGink || str.length() <= 0) {
            return;
        }
        File file = new File(str);
        if (file.exists()) {
            String string = file.toURI().toString();
            Log.d(DebugLog.GAME_TAG, "Glink startImageWrite");
            Glink.startImageWrite(IF.getInstance(), -1, "", "", string);
        }
    }

    @Override // org.hcg.stac.empire.publish.AbstractPublishImpl, org.hcg.stac.empire.publish.IPublishChannel
    public String getPaymentCurrencyCode(String str) {
        return super.getPaymentCurrencyCode(str);
    }

    @Override // org.hcg.stac.empire.publish.AbstractPublishImpl, org.hcg.stac.empire.publish.IPublishChannel
    public void reportWithConversionIdForAdwords(String str, String str2, String str3, boolean z, String str4) {
        if (str4.equals("elex")) {
            AdWordsConversionReporter.reportWithConversionId(GameContext.getActivityInstance(), str, str2, str3, z);
        } else {
            AdWordsConversionReporter.reportWithConversionId(GameContext.getActivityInstance(), str, str2, str3, str4, z);
        }
    }

    @Override // org.hcg.stac.empire.publish.AbstractPublishImpl, org.hcg.stac.empire.publish.IPublishChannel
    public boolean isSupportFCM() {
        return FcmPush.isFCMSupport;
    }

    @Override // org.hcg.stac.empire.publish.AbstractPublishImpl, org.hcg.stac.empire.publish.IPublishChannel
    public void registerFCM() {
        FcmPush.register();
    }

    @Override // org.hcg.stac.empire.publish.AbstractPublishImpl, org.hcg.stac.empire.publish.IPublishChannel
    public void initFCM(Context context, String str) {
        FcmPush.init(context, str);
    }

    @Override // org.hcg.stac.empire.publish.AbstractPublishImpl, org.hcg.stac.empire.publish.IPublishChannel
    public void reCheckLocalOrders() {
        CatappultPayApplication.reCheckLocalOrders();
    }

    @Override // org.hcg.stac.empire.publish.AbstractPublishImpl, org.hcg.stac.empire.publish.IPublishChannel
    public void onConsumeCallback(String str, int i) {
        CatappultPayApplication.comsumeCatappultOrder(str);
    }

    @Override // org.hcg.stac.empire.publish.AbstractPublishImpl, org.hcg.stac.empire.publish.IPublishChannel
    public void onGameSwitchInitFinished() {
        CatappultPayApplication.setCatappultFixEnable(GameSwitchManager.isEnable(GameSwitchConstants.CATAPPULT_PAYMENT_FIX));
        if (EmpireApplication.useNativePayment) {
            new Handler(Looper.getMainLooper()).post(new Runnable() { // from class: com.clash.of.publish.GlobalPublishImpl.3
                @Override // java.lang.Runnable
                public void run() {
                    CatappultPayApplication.install(GameContext.getActivityInstance().getApplication(), "http://cnpay.cok.elexapp.com:8080/gameservice", EmpireApplication.APPCOINS_PAY_KEY, new CatappultPayApplication.PurchaseUpdateListener() { // from class: com.clash.of.publish.GlobalPublishImpl.3.1
                        @Override // com.hcg.catappultpaysdk.CatappultPayApplication.PurchaseUpdateListener
                        public void onSuccess() {
                            Native.postNotification("RESET_GAME_PAYMENT_STATUS");
                        }

                        @Override // com.hcg.catappultpaysdk.CatappultPayApplication.PurchaseUpdateListener
                        public void onFail(int i) {
                            Native.postNotification("RESET_GAME_PAYMENT_STATUS");
                        }

                        @Override // com.hcg.catappultpaysdk.CatappultPayApplication.PurchaseUpdateListener
                        public void onCancel() {
                            Native.postNotification("RESET_GAME_PAYMENT_STATUS");
                        }
                    });
                }
            });
        }
    }
}
