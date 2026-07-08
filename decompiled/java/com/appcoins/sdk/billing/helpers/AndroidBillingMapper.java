package com.appcoins.sdk.billing.helpers;

import android.content.Intent;
import android.os.Bundle;
import android.util.Base64;
import com.amazon.identity.auth.map.device.token.Token;
import com.appcoins.sdk.billing.LaunchBillingFlowResult;
import com.appcoins.sdk.billing.Purchase;
import com.appcoins.sdk.billing.PurchasesResult;
import com.appcoins.sdk.billing.ResponseCode;
import com.appcoins.sdk.billing.SkuDetails;
import com.appcoins.sdk.billing.SkuDetailsResult;
import com.appcoins.sdk.billing.listeners.PurchaseData;
import com.appcoins.sdk.billing.utils.AppcoinsBillingConstants;
import com.appcoins.sdk.core.logger.Logger;
import com.google.firebase.analytics.FirebaseAnalytics;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public class AndroidBillingMapper {
    public static PurchasesResult mapPurchases(Bundle bundle, String skuType) {
        String string;
        int i;
        boolean z;
        int i2 = bundle.getInt("RESPONSE_CODE");
        ArrayList arrayList = new ArrayList();
        ArrayList<String> stringArrayList = bundle.getStringArrayList("INAPP_PURCHASE_DATA_LIST");
        ArrayList<String> stringArrayList2 = bundle.getStringArrayList("INAPP_DATA_SIGNATURE_LIST");
        ArrayList<String> stringArrayList3 = bundle.getStringArrayList(AppcoinsBillingConstants.INAPP_PURCHASE_ID_LIST);
        if (stringArrayList != null && stringArrayList2 != null && stringArrayList3 != null) {
            for (int i3 = 0; i3 < stringArrayList.size(); i3++) {
                String str = stringArrayList.get(i3);
                String str2 = stringArrayList2.get(i3);
                try {
                    JSONObject jSONObject = new JSONObject(str);
                    String string2 = jSONObject.getString(PurchaseData.ORDER_ID);
                    String string3 = jSONObject.getString(PurchaseData.PACKAGE_NAME);
                    String string4 = jSONObject.getString(PurchaseData.PRODUCT_ID);
                    long j = jSONObject.getLong(PurchaseData.PURCHASE_TIME);
                    int i4 = jSONObject.getInt(PurchaseData.PURCHASE_STATE);
                    try {
                        string = jSONObject.has("developerPayload") ? jSONObject.getString("developerPayload") : null;
                    } catch (JSONException e) {
                        Logger.logDebug("Field error" + e.getLocalizedMessage());
                        string = null;
                    }
                    try {
                    } catch (JSONException e2) {
                        Logger.logDebug("Field error " + e2.getLocalizedMessage());
                    }
                    String string5 = jSONObject.has(Token.KEY_TOKEN) ? jSONObject.getString(Token.KEY_TOKEN) : null;
                    String string6 = string5 == null ? jSONObject.getString("purchaseToken") : string5;
                    try {
                        z = jSONObject.has("autoRenewing") ? jSONObject.getBoolean("autoRenewing") : false;
                        i = 0;
                    } catch (JSONException e3) {
                        Logger.logDebug("Field error " + e3.getLocalizedMessage());
                        i = 0;
                        z = false;
                    }
                    try {
                        arrayList.add(new Purchase(string2, skuType, str, Base64.decode(str2, i), j, i4, string, string6, string3, string4, z));
                    } catch (JSONException e4) {
                        e = e4;
                        Logger.logError("Failed to map Purchase: " + e);
                    }
                } catch (JSONException e5) {
                    e = e5;
                    Logger.logError("Failed to map Purchase: " + e);
                }
            }
        }
        return new PurchasesResult(arrayList, i2);
    }

    public static Bundle mapArrayListToBundleSkuDetails(List<String> skus) {
        Bundle bundle = new Bundle();
        bundle.putStringArrayList("ITEM_ID_LIST", (ArrayList) skus);
        return bundle;
    }

    public static SkuDetailsResult mapBundleToHashMapSkuDetails(String skuType, Bundle bundle) {
        ArrayList<String> stringArrayList;
        ArrayList arrayList = new ArrayList();
        if (bundle.containsKey("DETAILS_LIST") && (stringArrayList = bundle.getStringArrayList("DETAILS_LIST")) != null) {
            Iterator<String> it = stringArrayList.iterator();
            while (it.hasNext()) {
                SkuDetails skuDetails = parseSkuDetails(skuType, it.next());
                if (skuDetails != null) {
                    arrayList.add(skuDetails);
                }
            }
        }
        int value = ResponseCode.ERROR.getValue();
        if (bundle.containsKey("RESPONSE_CODE")) {
            value = ((Integer) bundle.get("RESPONSE_CODE")).intValue();
        }
        return new SkuDetailsResult(arrayList, value);
    }

    public static LaunchBillingFlowResult mapBundleToHashMapGetIntent(Bundle bundle) {
        return new LaunchBillingFlowResult(bundle.getInt("RESPONSE_CODE"), (Intent) bundle.getParcelable("BUY_INTENT"));
    }

    private static SkuDetails parseSkuDetails(String skuType, String skuDetailsData) {
        try {
            JSONObject jSONObject = new JSONObject(skuDetailsData);
            return new SkuDetails(skuType, jSONObject.getString(PurchaseData.PRODUCT_ID), jSONObject.getString("type"), jSONObject.getString(FirebaseAnalytics.Param.PRICE), jSONObject.getLong("price_amount_micros"), jSONObject.getString("price_currency_code"), jSONObject.getString("appc_price"), jSONObject.getLong("appc_price_amount_micros"), jSONObject.getString("appc_price_currency_code"), jSONObject.getString("fiat_price"), jSONObject.getLong("fiat_price_amount_micros"), jSONObject.getString("fiat_price_currency_code"), jSONObject.getString("title"), jSONObject.has("description") ? jSONObject.getString("description") : null);
        } catch (JSONException e) {
            Logger.logError("Failed to parse SkuDetails: " + e);
            return null;
        }
    }
}
