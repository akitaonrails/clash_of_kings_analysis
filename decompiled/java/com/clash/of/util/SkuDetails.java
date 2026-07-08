package com.clash.of.util;

import com.appcoins.sdk.billing.listeners.PurchaseData;
import com.google.firebase.analytics.FirebaseAnalytics;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public class SkuDetails {
    String mCurrencyCode;
    String mDescription;
    String mItemType;
    String mJson;
    String mPrice;
    String mSku;
    String mTitle;
    String mType;

    public SkuDetails(String str) throws JSONException {
        this(IabHelper.ITEM_TYPE_INAPP, str);
    }

    public SkuDetails(String str, String str2) throws JSONException {
        try {
            this.mItemType = str;
            this.mJson = str2;
            JSONObject jSONObject = new JSONObject(this.mJson);
            if (jSONObject.has("price_currency_code")) {
                this.mCurrencyCode = jSONObject.optString("price_currency_code");
            }
            this.mSku = jSONObject.optString(PurchaseData.PRODUCT_ID);
            this.mType = jSONObject.optString("type");
            this.mPrice = jSONObject.optString(FirebaseAnalytics.Param.PRICE);
            this.mTitle = jSONObject.optString("title");
            this.mDescription = jSONObject.optString("description");
        } catch (Exception unused) {
        }
    }

    public String getSku() {
        return this.mSku;
    }

    public String getType() {
        return this.mType;
    }

    public String getPrice() {
        return this.mPrice;
    }

    public String getTitle() {
        return this.mTitle;
    }

    public String getDescription() {
        return this.mDescription;
    }

    public String getPriceCurrencyCode() {
        return this.mCurrencyCode;
    }

    public String toString() {
        return "SkuDetails:" + this.mJson;
    }
}
