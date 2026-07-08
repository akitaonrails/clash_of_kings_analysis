package com.clash.of.pay;

import android.app.Activity;
import android.content.Intent;
import android.content.pm.ResolveInfo;
import android.net.Uri;
import android.util.Log;
import com.appcoins.sdk.billing.utils.AppcoinsBillingConstants;
import com.clash.of.kings.EmpireActivity;
import com.google.firebase.analytics.FirebaseAnalytics;
import com.hcg.cok.gp.BuildConfig;
import java.io.IOException;
import java.util.Iterator;
import okhttp3.Call;
import okhttp3.Callback;
import okhttp3.FormBody;
import okhttp3.OkHttpClient;
import okhttp3.Request;
import okhttp3.Response;
import org.cocos2dx.ext.Native;
import org.hcg.IF.IF;
import org.hcg.IF.Payment;
import org.hcg.stac.empire.pay.PayItemData;
import org.hcg.util.AOEUtil;

/* JADX INFO: loaded from: classes.dex */
public class PayCatappult extends Payment {
    private static final String CATAPPULT_CREATE_PAY_URL = "http://p1cok.elexapp.com/gameservice/generate_one_step_pay_url.php";
    public static final String CATAPPULT_TRANSACTION_URL = "https://apichain.catappult.io/transaction/inapp";
    public static final int RC_CATAPPULT_ONE_STEP_PAYMENT = 72597259;
    private static final String SIG_KEY = "wnY*AaI2%mBh%Zkf7DcH#jq60eM3SD2a*p49OFY&@XCHR*TGXXDuSUtscFBRE096";

    @Override // org.hcg.IF.Payment
    public void buyGold(String str, String str2, String str3) {
        PayItemData payItemData = new PayItemData();
        payItemData.setUserId(Native.nativeGetUID());
        payItemData.setItemId(str2);
        payItemData.setPriceWithGoldType(str);
        String orderId = payItemData.getOrderId();
        StringBuilder sb = new StringBuilder("http://cnpay.cok.elexapp.com:8080/gameservice/paymentcallback/catappultUSDcom.hcg.cok.gp");
        sb.append(orderId);
        sb.append(str);
        sb.append(payItemData.getPrice());
        sb.append(SIG_KEY);
        Log.e("source_sig", sb.toString());
        String mD5Str = AOEUtil.MD5.getMD5Str(sb.toString());
        OkHttpClient okHttpClient = new OkHttpClient();
        FormBody.Builder builder = new FormBody.Builder();
        builder.add("value", String.valueOf(payItemData.getPrice()));
        builder.add(FirebaseAnalytics.Param.CURRENCY, "USD");
        builder.add("product", str);
        builder.add("domain", BuildConfig.APPLICATION_ID);
        builder.add(AppcoinsBillingConstants.ORDER_REFERENCE, orderId);
        builder.add("callback_url", "http://cnpay.cok.elexapp.com:8080/gameservice/paymentcallback/catappult");
        builder.add("sig", mD5Str);
        okHttpClient.newCall(new Request.Builder().url(CATAPPULT_CREATE_PAY_URL).post(builder.build()).build()).enqueue(new Callback() { // from class: com.clash.of.pay.PayCatappult.1
            @Override // okhttp3.Callback
            public void onFailure(Call call, IOException iOException) {
                Native.postNotification("RESET_GAME_PAYMENT_STATUS");
            }

            @Override // okhttp3.Callback
            public void onResponse(Call call, Response response) throws IOException {
                if (response.isSuccessful()) {
                    PayCatappult.this.startPurchase(response.body().string());
                } else {
                    Native.postNotification("RESET_GAME_PAYMENT_STATUS");
                }
            }
        });
    }

    public void startPurchase(String str) {
        Log.i(EmpireActivity.TAG, "osp url=" + str);
        try {
            IF.getInstance().startActivityForResult(buildTargetIntent(str), RC_CATAPPULT_ONE_STEP_PAYMENT);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    private Intent buildTargetIntent(String str) {
        Intent intent = new Intent("android.intent.action.VIEW");
        intent.setData(Uri.parse(str));
        Iterator<ResolveInfo> it = IF.getInstance().getApplicationContext().getPackageManager().queryIntentActivities(intent, 65536).iterator();
        while (true) {
            if (!it.hasNext()) {
                break;
            }
            ResolveInfo next = it.next();
            if (next.activityInfo.packageName.equals(com.appcoins.billing.sdk.BuildConfig.APTOIDE_PACKAGE_NAME)) {
                intent.setPackage(next.activityInfo.packageName);
                break;
            }
            if (next.activityInfo.packageName.equals("com.appcoins.wallet")) {
                intent.setPackage(next.activityInfo.packageName);
            }
        }
        return intent;
    }

    public static void onActivityResult(int i, int i2, Intent intent, Activity activity) {
        if (72597259 == i) {
            Native.postNotification("RESET_GAME_PAYMENT_STATUS");
        }
    }
}
