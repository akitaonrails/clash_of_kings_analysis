package com.hcg.catappultpaysdk;

import android.app.Activity;
import android.app.Application;
import android.content.Context;
import android.os.Handler;
import android.os.Looper;
import android.util.Log;
import android.widget.Toast;
import androidx.room.Room;
import com.appcoins.sdk.billing.AppcoinsBillingClient;
import com.appcoins.sdk.billing.BillingFlowParams;
import com.appcoins.sdk.billing.Purchase;
import com.appcoins.sdk.billing.PurchasesUpdatedListener;
import com.appcoins.sdk.billing.ResponseCode;
import com.appcoins.sdk.billing.SkuDetails;
import com.appcoins.sdk.billing.SkuDetailsParams;
import com.appcoins.sdk.billing.helpers.CatapultBillingAppCoinsFactory;
import com.appcoins.sdk.billing.listeners.AppCoinsBillingStateListener;
import com.appcoins.sdk.billing.listeners.ConsumeResponseListener;
import com.appcoins.sdk.billing.listeners.SkuDetailsResponseListener;
import com.appcoins.sdk.billing.types.SkuType;
import com.hcg.catappultpaysdk.db.OrderDataBase;
import com.hcg.catappultpaysdk.db.model.LocalOrder;
import java.io.IOException;
import java.lang.ref.WeakReference;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Iterator;
import java.util.List;
import java.util.Locale;
import java.util.concurrent.TimeUnit;
import okhttp3.Call;
import okhttp3.Callback;
import okhttp3.ConnectionSpec;
import okhttp3.OkHttpClient;
import okhttp3.Request;
import okhttp3.Response;
import okhttp3.TlsVersion;
import okhttp3.logging.HttpLoggingInterceptor;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes5.dex */
public class CatappultPayApplication {
    private static OrderDataBase DB = null;
    private static final String PREF_CATAPPULT_FIX_KEY = "pref_catappult_fix_key";
    private static final String PREF_CATAPPULT_SP = "pref_catappult_sp";
    private static final String TAG = "CatappultPayApplication";
    private static WeakReference<Application> applicationWeakReference = null;
    static String base64EncodedPublicKey = "";
    private static AppcoinsBillingClient cab = null;
    private static volatile boolean isConnected = false;
    private static volatile boolean isIniting;
    private static PurchaseUpdateListener mListener;
    public static String verifyUrl;
    static HttpLoggingInterceptor heavyClientLogger = new HttpLoggingInterceptor();
    static ConnectionSpec spec = new ConnectionSpec.Builder(ConnectionSpec.COMPATIBLE_TLS).tlsVersions(TlsVersion.TLS_1_2, TlsVersion.TLS_1_1, TlsVersion.TLS_1_0).allEnabledCipherSuites().build();
    static ConnectionSpec spec1 = new ConnectionSpec.Builder(ConnectionSpec.CLEARTEXT).build();
    static final OkHttpClient client = new OkHttpClient.Builder().writeTimeout(10, TimeUnit.SECONDS).readTimeout(10, TimeUnit.SECONDS).addInterceptor(heavyClientLogger).connectionSpecs(Arrays.asList(spec, spec1)).build();
    static SkuDetailsResponseListener skuDetailsResponseListener = new SkuDetailsResponseListener() { // from class: com.hcg.catappultpaysdk.CatappultPayApplication.1
        @Override // com.appcoins.sdk.billing.listeners.SkuDetailsResponseListener
        public void onSkuDetailsResponse(int responseCode, List<SkuDetails> skuDetailsList) {
            if (responseCode == ResponseCode.OK.getValue()) {
                Log.d(CatappultPayApplication.TAG, "查询商品详情成功!");
                if (skuDetailsList != null && !skuDetailsList.isEmpty()) {
                    Iterator<SkuDetails> it = skuDetailsList.iterator();
                    int i = 0;
                    while (it.hasNext()) {
                        i++;
                        Log.d(CatappultPayApplication.TAG, "skuDetail:" + i + "\n" + it.next().toString());
                    }
                    return;
                }
                Log.d(CatappultPayApplication.TAG, "查询商品详情成功!返回值为空");
                return;
            }
            Log.d(CatappultPayApplication.TAG, "查询商品详情失败!" + responseCode + " message:" + ResponseCode.values()[responseCode].name());
        }
    };
    static ConsumeResponseListener consumeResponseListener = new ConsumeResponseListener() { // from class: com.hcg.catappultpaysdk.CatappultPayApplication.2
        @Override // com.appcoins.sdk.billing.listeners.ConsumeResponseListener
        public void onConsumeResponse(int responseCode, String purchaseToken) {
            Log.d(CatappultPayApplication.TAG, "Consumption finished. Purchase: " + purchaseToken + ", result: " + responseCode);
            if (responseCode == ResponseCode.OK.getValue()) {
                Log.d(CatappultPayApplication.TAG, "Consumption successful. Provisioning.");
                LocalOrder localOrderByToken = (CatappultPayApplication.DB == null || CatappultPayApplication.DB.orderDao() == null) ? null : CatappultPayApplication.DB.orderDao().getLocalOrderByToken(purchaseToken);
                if (localOrderByToken != null) {
                    localOrderByToken.setOrderState(2);
                    CatappultPayApplication.DB.orderDao().updateOrder(localOrderByToken);
                    Log.d(CatappultPayApplication.TAG, "支付成功,消耗成功：sku:" + localOrderByToken.getSku() + " token:" + localOrderByToken.getPurchaseToken() + " devPayload:" + localOrderByToken.getDeveloperPayload() + " LocalOrderId:" + localOrderByToken.getLocalOrderId() + " purchaseOrderId:" + localOrderByToken.getPurchaseOrderId());
                    if (!CatappultPayApplication.isFixLogicEnable()) {
                        CatappultPayApplication.validateOrder(localOrderByToken.getSku(), purchaseToken);
                    }
                }
            } else {
                Log.d(CatappultPayApplication.TAG, "Error while consuming token: " + purchaseToken);
            }
            Log.d(CatappultPayApplication.TAG, "End consumption flow.");
        }
    };
    static PurchasesUpdatedListener purchasesUpdatedListener = new PurchasesUpdatedListener() { // from class: com.hcg.catappultpaysdk.CatappultPayApplication.3
        @Override // com.appcoins.sdk.billing.PurchasesUpdatedListener
        public void onPurchasesUpdated(final int responseCode, List<Purchase> purchases) {
            if (responseCode == ResponseCode.OK.getValue()) {
                for (Purchase purchase : purchases) {
                    if (CatappultPayApplication.mListener != null) {
                        CatappultPayApplication.mListener.onSuccess();
                    }
                    String token = purchase.getToken();
                    Log.d(CatappultPayApplication.TAG, "支付成功：sku:" + purchase.getSku() + " token:" + purchase.getToken() + " devPayload:" + purchase.getDeveloperPayload() + " orderId:" + purchase.getOrderId());
                    LocalOrder localOrder = CatappultPayApplication.DB.orderDao().getLocalOrder(purchase.getDeveloperPayload());
                    localOrder.setPurchaseOrderId(purchase.getOrderId());
                    localOrder.setPurchaseToken(purchase.getToken());
                    localOrder.setDeveloperPayload(purchase.getDeveloperPayload());
                    localOrder.setSku(purchase.getSku());
                    localOrder.setOrderState(1);
                    CatappultPayApplication.DB.orderDao().updateOrder(localOrder);
                    if (!CatappultPayApplication.isFixLogicEnable()) {
                        CatappultPayApplication.cab.consumeAsync(token, CatappultPayApplication.consumeResponseListener);
                    } else {
                        Native.nativeCallPayInfo(purchase.getSku(), token, responseCode, purchase.getOrderId());
                    }
                }
                return;
            }
            if (CatappultPayApplication.isFixLogicEnable() && purchases != null) {
                Iterator<Purchase> it = purchases.iterator();
                while (it.hasNext()) {
                    Purchase next = it.next();
                    String orderId = "";
                    String sku = next != null ? next.getSku() : "";
                    String token2 = next != null ? next.getToken() : "";
                    if (next != null) {
                        orderId = next.getOrderId();
                    }
                    Native.nativeCallPayInfo(sku, token2, responseCode, orderId);
                }
            }
            if (CatappultPayApplication.mListener != null) {
                if (responseCode == ResponseCode.USER_CANCELED.getValue()) {
                    CatappultPayApplication.mListener.onCancel();
                } else {
                    CatappultPayApplication.mListener.onFail(responseCode);
                }
            }
            new Handler(Looper.getMainLooper()).post(new Runnable() { // from class: com.hcg.catappultpaysdk.CatappultPayApplication.3.1
                @Override // java.lang.Runnable
                public void run() {
                    Toast.makeText((Context) CatappultPayApplication.applicationWeakReference.get(), String.format(Locale.ENGLISH, "response code: %d -> %s", Integer.valueOf(responseCode), ResponseCode.values()[responseCode].name()), 1);
                }
            });
        }
    };
    static AppCoinsBillingStateListener appCoinsBillingStateListener = new AppCoinsBillingStateListener() { // from class: com.hcg.catappultpaysdk.CatappultPayApplication.4
        @Override // com.appcoins.sdk.billing.listeners.AppCoinsBillingStateListener
        public void onBillingSetupFinished(int responseCode) {
            boolean unused = CatappultPayApplication.isIniting = false;
            if (responseCode != ResponseCode.OK.getValue()) {
                Log.d(CatappultPayApplication.TAG, "Problem setting up in-app billing:" + responseCode);
            } else {
                Log.d(CatappultPayApplication.TAG, "Billing:Message: onBillingSetupFinished");
                boolean unused2 = CatappultPayApplication.isConnected = true;
                CatappultPayApplication.checkPendingConsumable();
                CatappultPayApplication.checkLocalPendingPurchase();
                CatappultPayApplication.queryInapps();
                Log.d(CatappultPayApplication.TAG, "Setup successful.Querying inventory");
            }
        }

        @Override // com.appcoins.sdk.billing.listeners.AppCoinsBillingStateListener
        public void onBillingServiceDisconnected() {
            Log.d(CatappultPayApplication.TAG, "Billing:Message: Disconnected");
            boolean unused = CatappultPayApplication.isIniting = false;
            boolean unused2 = CatappultPayApplication.isConnected = false;
            if (CatappultPayApplication.applicationWeakReference == null || CatappultPayApplication.applicationWeakReference.get() == null) {
                return;
            }
            CatappultPayApplication.initCab((Application) CatappultPayApplication.applicationWeakReference.get());
        }
    };
    private static boolean isFixLogicEnable = false;

    public interface PurchaseUpdateListener {
        void onCancel();

        void onFail(int code);

        void onSuccess();
    }

    private void checkSubscriptions() {
    }

    public static void install(Application application, String verifyUrlPa, String iabPublicKey, PurchaseUpdateListener listener) {
        Log.d(TAG, "install 开始，等待游戏开关接口结果");
        if (isIniting) {
            Log.d(TAG, "已经在初始化，忽略本次");
            return;
        }
        isIniting = true;
        verifyUrl = verifyUrlPa + "/paymentcallback/catappult_new";
        mListener = listener;
        base64EncodedPublicKey = iabPublicKey;
        applicationWeakReference = new WeakReference<>(application);
        heavyClientLogger.setLevel(HttpLoggingInterceptor.Level.NONE);
        initCab(application);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void initCab(Application application) {
        if (DB == null) {
            DB = (OrderDataBase) Room.databaseBuilder(application, OrderDataBase.class, "orderDB").allowMainThreadQueries().build();
        }
        if (cab == null) {
            cab = CatapultBillingAppCoinsFactory.BuildAppcoinsBilling(application, base64EncodedPublicKey, purchasesUpdatedListener);
        }
        if (isConnected) {
            return;
        }
        cab.startConnection(appCoinsBillingStateListener);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static synchronized void checkPendingConsumable() {
        Log.d(TAG, "开始检查未消耗的订单");
        if (cab == null) {
            Log.d(TAG, "开始检查未消耗的订单错误：还未初始化");
        } else {
            new Thread(new Runnable() { // from class: com.hcg.catappultpaysdk.CatappultPayApplication.5
                @Override // java.lang.Runnable
                public void run() {
                    for (Purchase purchase : CatappultPayApplication.cab.queryPurchases(SkuType.inapp.toString()).getPurchases()) {
                        if (purchase == null) {
                            Log.d(CatappultPayApplication.TAG, "未消耗订单：查询到一个空单子，忽略");
                        } else {
                            Log.d(CatappultPayApplication.TAG, "未消耗订单：sku:" + purchase.getSku() + " token:" + purchase.getToken() + " devPayload:" + purchase.getDeveloperPayload() + " orderId:" + purchase.getOrderId());
                            if (CatappultPayApplication.DB != null && CatappultPayApplication.DB.orderDao() != null) {
                                LocalOrder localOrder = CatappultPayApplication.DB.orderDao().getLocalOrder(purchase.getDeveloperPayload());
                                Log.d(CatappultPayApplication.TAG, "本地订单不为空");
                                localOrder.setPurchaseOrderId(purchase.getOrderId());
                                localOrder.setPurchaseToken(purchase.getToken());
                                localOrder.setDeveloperPayload(purchase.getDeveloperPayload());
                                localOrder.setSku(purchase.getSku());
                                localOrder.setOrderState(1);
                                CatappultPayApplication.DB.orderDao().updateOrder(localOrder);
                            } else {
                                Log.d(CatappultPayApplication.TAG, "未消耗订单：DB ==null || db.orderDao 为空");
                            }
                            if (!CatappultPayApplication.isFixLogicEnable()) {
                                CatappultPayApplication.cab.consumeAsync(purchase.getToken(), CatappultPayApplication.consumeResponseListener);
                            } else {
                                Native.nativeCallPayInfo(purchase.getSku(), purchase.getToken(), 0, purchase.getOrderId());
                            }
                        }
                    }
                }
            }).start();
        }
    }

    public static void comsumeCatappultOrder(String token) {
        Log.d(TAG, "游戏调用消耗接口：消耗token：" + token);
        AppcoinsBillingClient appcoinsBillingClient = cab;
        if (appcoinsBillingClient != null) {
            appcoinsBillingClient.consumeAsync(token, consumeResponseListener);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static synchronized void checkLocalPendingPurchase() {
        List<LocalOrder> unFinishedOrders;
        if (isFixLogicEnable()) {
            Log.d(TAG, "检查本地没有处理的订单,新逻辑生效，本地数据库不检查");
            return;
        }
        Log.d(TAG, "检查本地没有处理的订单");
        OrderDataBase orderDataBase = DB;
        if (orderDataBase != null && (unFinishedOrders = orderDataBase.orderDao().getUnFinishedOrders()) != null && !unFinishedOrders.isEmpty()) {
            for (LocalOrder localOrder : unFinishedOrders) {
                Log.d(TAG, "支付成功，但是没有验单：sku:" + localOrder.getSku() + " token:" + localOrder.getPurchaseToken() + " devPayload:" + localOrder.getDeveloperPayload() + " LocalOrderId:" + localOrder.getLocalOrderId() + " purchaseOrderId:" + localOrder.getPurchaseOrderId());
                if (!isFixLogicEnable()) {
                    validateOrder(localOrder.getSku(), localOrder.getPurchaseToken());
                } else {
                    Native.nativeCallPayInfo(localOrder.getSku(), localOrder.getPurchaseToken(), 0, localOrder.getPurchaseOrderId());
                }
            }
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void validateOrder(String sku, String purchaseToken) {
        String str = verifyUrl + "?sku=" + sku + "&purchaseToken=" + purchaseToken;
        Log.d(TAG, "开始验单，请求地址:" + str);
        client.newCall(new Request.Builder().url(str).get().build()).enqueue(new Callback() { // from class: com.hcg.catappultpaysdk.CatappultPayApplication.6
            @Override // okhttp3.Callback
            public void onFailure(Call call, IOException e) {
                Log.d(CatappultPayApplication.TAG, "验单失败:" + e.toString());
            }

            @Override // okhttp3.Callback
            public void onResponse(Call call, Response response) throws IOException {
                if (response.isSuccessful()) {
                    try {
                        JSONObject jSONObject = new JSONObject(response.body().string());
                        int iOptInt = jSONObject.optInt("status");
                        String strOptString = jSONObject.optString("retData");
                        if (iOptInt == 0 || "success".equals(strOptString)) {
                            Log.d(CatappultPayApplication.TAG, "验单成功:");
                            LocalOrder localOrder = CatappultPayApplication.DB.orderDao().getLocalOrder(jSONObject.optString("developerPayload"));
                            if (localOrder != null) {
                                localOrder.setOrderState(3);
                                CatappultPayApplication.DB.orderDao().updateOrder(localOrder);
                            }
                        } else {
                            Log.d(CatappultPayApplication.TAG, "本地订单验单失败");
                        }
                        return;
                    } catch (Exception e) {
                        Log.d(CatappultPayApplication.TAG, "exception :validateOrder", e);
                        return;
                    }
                }
                Log.d(CatappultPayApplication.TAG, "本地订单验单失败:");
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void queryInapps() {
        ArrayList arrayList = new ArrayList();
        SkuDetailsParams skuDetailsParams = new SkuDetailsParams();
        skuDetailsParams.setItemType(SkuType.inapp.toString());
        skuDetailsParams.setMoreItemSkus(arrayList);
        cab.querySkuDetailsAsync(skuDetailsParams, skuDetailsResponseListener);
    }

    private static void querySubs() {
        ArrayList arrayList = new ArrayList();
        SkuDetailsParams skuDetailsParams = new SkuDetailsParams();
        skuDetailsParams.setItemType(SkuType.subs.toString());
        skuDetailsParams.setMoreItemSkus(arrayList);
        cab.querySkuDetailsAsync(skuDetailsParams, skuDetailsResponseListener);
    }

    public static void startPurchase(final Activity activity, final String sku, final String developerPayload) {
        if (cab == null) {
            Log.d(TAG, "Billing service is not ready yet to make purchases.");
            Native.nativeCallPayInfo(sku, "", 1, "");
        } else {
            Log.d(TAG, "Launching purchase flow.");
            final BillingFlowParams billingFlowParams = new BillingFlowParams(sku, SkuType.inapp.toString(), null, developerPayload, "BDS");
            new Thread(new Runnable() { // from class: com.hcg.catappultpaysdk.CatappultPayApplication$$ExternalSyntheticLambda0
                @Override // java.lang.Runnable
                public final void run() {
                    CatappultPayApplication.lambda$startPurchase$0(developerPayload, sku, activity, billingFlowParams);
                }
            }).start();
        }
    }

    static /* synthetic */ void lambda$startPurchase$0(String str, String str2, Activity activity, BillingFlowParams billingFlowParams) {
        PurchaseUpdateListener purchaseUpdateListener;
        DB.orderDao().insertOneOrder(new LocalOrder(str, 0, "", "", "", SkuType.inapp.toString(), str, str2));
        int iLaunchBillingFlow = cab.launchBillingFlow(activity, billingFlowParams);
        Log.d(TAG, "Error purchasing with response code : " + iLaunchBillingFlow);
        if (iLaunchBillingFlow == ResponseCode.OK.getValue() || (purchaseUpdateListener = mListener) == null) {
            return;
        }
        purchaseUpdateListener.onFail(iLaunchBillingFlow);
    }

    public static synchronized void reCheckLocalOrders() {
        Log.d(TAG, "reCheckLocalOrders");
        checkPendingConsumable();
        checkLocalPendingPurchase();
    }

    public static void setCatappultFixEnable(boolean enable) {
        WeakReference<Application> weakReference = applicationWeakReference;
        if (weakReference != null && weakReference.get() != null) {
            applicationWeakReference.get().getSharedPreferences(PREF_CATAPPULT_SP, 0).edit().putBoolean(PREF_CATAPPULT_FIX_KEY, enable).apply();
        }
        isFixLogicEnable = enable;
    }

    public static boolean isFixLogicEnable() {
        WeakReference<Application> weakReference = applicationWeakReference;
        if (weakReference != null && weakReference.get() != null) {
            return applicationWeakReference.get().getSharedPreferences(PREF_CATAPPULT_SP, 0).getBoolean(PREF_CATAPPULT_FIX_KEY, isFixLogicEnable);
        }
        return isFixLogicEnable;
    }
}
