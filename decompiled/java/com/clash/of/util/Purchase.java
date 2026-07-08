package com.clash.of.util;

import com.amazon.identity.auth.map.device.token.Token;
import com.appcoins.sdk.billing.listeners.PurchaseData;
import org.apache.commons.lang3.StringUtils;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public class Purchase {
    String mDeveloperPayload;
    String mItemType;
    String mOrderId;
    String mOriginalJson;
    String mPackageName;
    int mPurchaseState;
    long mPurchaseTime;
    String mSignature;
    String mSku;
    String mToken;

    public Purchase(String str, String str2, String str3) throws JSONException {
        this.mItemType = str;
        this.mOriginalJson = str2;
        JSONObject jSONObject = new JSONObject(this.mOriginalJson);
        this.mOrderId = jSONObject.optString(PurchaseData.ORDER_ID);
        this.mPackageName = jSONObject.optString(PurchaseData.PACKAGE_NAME);
        this.mSku = jSONObject.optString(PurchaseData.PRODUCT_ID);
        this.mPurchaseTime = jSONObject.optLong(PurchaseData.PURCHASE_TIME);
        this.mPurchaseState = jSONObject.optInt(PurchaseData.PURCHASE_STATE);
        this.mDeveloperPayload = jSONObject.optString("developerPayload");
        this.mToken = jSONObject.optString(Token.KEY_TOKEN, jSONObject.optString("purchaseToken"));
        this.mSignature = str3;
        if (StringUtils.isBlank(this.mOrderId) && StringUtils.isBlank(this.mDeveloperPayload)) {
            this.mOrderId = this.mToken;
        }
    }

    public String getItemType() {
        return this.mItemType;
    }

    public String getOrderId() {
        return this.mOrderId;
    }

    public String getPackageName() {
        return this.mPackageName;
    }

    public String getSku() {
        return this.mSku;
    }

    public long getPurchaseTime() {
        return this.mPurchaseTime;
    }

    public int getPurchaseState() {
        return this.mPurchaseState;
    }

    public String getDeveloperPayload() {
        return this.mDeveloperPayload;
    }

    public String getToken() {
        return this.mToken;
    }

    public String getOriginalJson() {
        return this.mOriginalJson;
    }

    public String getSignature() {
        return this.mSignature;
    }

    public boolean getIsSubscribe() {
        return this.mItemType.equals(IabHelper.ITEM_TYPE_SUBS);
    }

    public String toString() {
        return "PurchaseInfo(type:" + this.mItemType + "):" + this.mOriginalJson;
    }
}
