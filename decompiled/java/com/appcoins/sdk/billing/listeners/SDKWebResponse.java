package com.appcoins.sdk.billing.listeners;

import android.content.Intent;
import com.appcoins.sdk.billing.utils.AppcoinsBillingConstants;
import com.appcoins.sdk.core.logger.Logger;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;
import org.json.JSONObject;

/* JADX INFO: compiled from: SDKWebResponse.kt */
/* JADX INFO: loaded from: classes.dex */
@Metadata(d1 = {"\u0000@\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0010\b\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0010\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0010\u000b\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\b\u0003\b\u0086\b\u0018\u0000 %2\u00020\u0001:\u0001%B\u000f\b\u0016\u0012\u0006\u0010\u0002\u001a\u00020\u0003¢\u0006\u0002\u0010\u0004B\u000f\b\u0016\u0012\u0006\u0010\u0005\u001a\u00020\u0006¢\u0006\u0002\u0010\u0007B1\u0012\u0006\u0010\u0005\u001a\u00020\u0006\u0012\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\t\u0012\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u000b\u0012\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\u000b¢\u0006\u0002\u0010\rJ\t\u0010\u0015\u001a\u00020\u0006HÆ\u0003J\u000b\u0010\u0016\u001a\u0004\u0018\u00010\tHÆ\u0003J\u000b\u0010\u0017\u001a\u0004\u0018\u00010\u000bHÆ\u0003J\u000b\u0010\u0018\u001a\u0004\u0018\u00010\u000bHÆ\u0003J7\u0010\u0019\u001a\u00020\u00002\b\b\u0002\u0010\u0005\u001a\u00020\u00062\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\u000bHÆ\u0001J\u0010\u0010\u001a\u001a\u00020\u00062\u0006\u0010\u0005\u001a\u00020\u0006H\u0002J\u0012\u0010\u001b\u001a\u00020\u001c2\b\u0010\u001d\u001a\u0004\u0018\u00010\u000bH\u0002J\u0013\u0010\u001e\u001a\u00020\u001f2\b\u0010 \u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010!\u001a\u00020\u0006HÖ\u0001J\u0012\u0010\"\u001a\u00020#2\n\b\u0002\u0010\u001d\u001a\u0004\u0018\u00010\u000bJ\t\u0010$\u001a\u00020\u000bHÖ\u0001R\u0013\u0010\n\u001a\u0004\u0018\u00010\u000b¢\u0006\b\n\u0000\u001a\u0004\b\u000e\u0010\u000fR\u0013\u0010\f\u001a\u0004\u0018\u00010\u000b¢\u0006\b\n\u0000\u001a\u0004\b\u0010\u0010\u000fR\u0013\u0010\b\u001a\u0004\u0018\u00010\t¢\u0006\b\n\u0000\u001a\u0004\b\u0011\u0010\u0012R\u0011\u0010\u0005\u001a\u00020\u0006¢\u0006\b\n\u0000\u001a\u0004\b\u0013\u0010\u0014¨\u0006&"}, d2 = {"Lcom/appcoins/sdk/billing/listeners/SDKWebResponse;", "", "jsonObject", "Lorg/json/JSONObject;", "(Lorg/json/JSONObject;)V", "responseCode", "", "(I)V", SDKWebResponse.PURCHASE_DATA, "Lcom/appcoins/sdk/billing/listeners/PurchaseData;", SDKWebResponse.DATA_SIGNATURE, "", SDKWebResponse.ORDER_REFERENCE, "(ILcom/appcoins/sdk/billing/listeners/PurchaseData;Ljava/lang/String;Ljava/lang/String;)V", "getDataSignature", "()Ljava/lang/String;", "getOrderReference", "getPurchaseData", "()Lcom/appcoins/sdk/billing/listeners/PurchaseData;", "getResponseCode", "()I", "component1", "component2", "component3", "component4", "copy", "createActivityResultFromResponseCode", "createPaymentResponseBundle", "Landroid/content/Intent;", "skuType", "equals", "", "other", "hashCode", "toSDKPaymentResponse", "Lcom/appcoins/sdk/billing/listeners/SDKPaymentResponse;", "toString", "Companion", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
public final /* data */ class SDKWebResponse {
    private static final Companion Companion = new Companion(null);

    @Deprecated
    public static final String DATA_SIGNATURE = "dataSignature";

    @Deprecated
    public static final String ORDER_REFERENCE = "orderReference";

    @Deprecated
    public static final String PURCHASE_DATA = "purchaseData";

    @Deprecated
    public static final String RESPONSE_CODE = "responseCode";
    private final String dataSignature;
    private final String orderReference;
    private final PurchaseData purchaseData;
    private final int responseCode;

    public static /* synthetic */ SDKWebResponse copy$default(SDKWebResponse sDKWebResponse, int i, PurchaseData purchaseData, String str, String str2, int i2, Object obj) {
        if ((i2 & 1) != 0) {
            i = sDKWebResponse.responseCode;
        }
        if ((i2 & 2) != 0) {
            purchaseData = sDKWebResponse.purchaseData;
        }
        if ((i2 & 4) != 0) {
            str = sDKWebResponse.dataSignature;
        }
        if ((i2 & 8) != 0) {
            str2 = sDKWebResponse.orderReference;
        }
        return sDKWebResponse.copy(i, purchaseData, str, str2);
    }

    private final int createActivityResultFromResponseCode(int responseCode) {
        switch (responseCode) {
            case 0:
            case 2:
            case 3:
            case 4:
            case 5:
            case 6:
            case 7:
            case 8:
                return -1;
            case 1:
                return 0;
            default:
                return 1;
        }
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final int getResponseCode() {
        return this.responseCode;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final PurchaseData getPurchaseData() {
        return this.purchaseData;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final String getDataSignature() {
        return this.dataSignature;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final String getOrderReference() {
        return this.orderReference;
    }

    public final SDKWebResponse copy(int responseCode, PurchaseData purchaseData, String dataSignature, String orderReference) {
        return new SDKWebResponse(responseCode, purchaseData, dataSignature, orderReference);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof SDKWebResponse)) {
            return false;
        }
        SDKWebResponse sDKWebResponse = (SDKWebResponse) other;
        return this.responseCode == sDKWebResponse.responseCode && Intrinsics.areEqual(this.purchaseData, sDKWebResponse.purchaseData) && Intrinsics.areEqual(this.dataSignature, sDKWebResponse.dataSignature) && Intrinsics.areEqual(this.orderReference, sDKWebResponse.orderReference);
    }

    public int hashCode() {
        int i = this.responseCode * 31;
        PurchaseData purchaseData = this.purchaseData;
        int iHashCode = (i + (purchaseData == null ? 0 : purchaseData.hashCode())) * 31;
        String str = this.dataSignature;
        int iHashCode2 = (iHashCode + (str == null ? 0 : str.hashCode())) * 31;
        String str2 = this.orderReference;
        return iHashCode2 + (str2 != null ? str2.hashCode() : 0);
    }

    public String toString() {
        return "SDKWebResponse(responseCode=" + this.responseCode + ", purchaseData=" + this.purchaseData + ", dataSignature=" + ((Object) this.dataSignature) + ", orderReference=" + ((Object) this.orderReference) + ')';
    }

    public SDKWebResponse(int i, PurchaseData purchaseData, String str, String str2) {
        this.responseCode = i;
        this.purchaseData = purchaseData;
        this.dataSignature = str;
        this.orderReference = str2;
    }

    public /* synthetic */ SDKWebResponse(int i, PurchaseData purchaseData, String str, String str2, int i2, DefaultConstructorMarker defaultConstructorMarker) {
        this(i, (i2 & 2) != 0 ? null : purchaseData, (i2 & 4) != 0 ? null : str, (i2 & 8) != 0 ? null : str2);
    }

    public final int getResponseCode() {
        return this.responseCode;
    }

    public final PurchaseData getPurchaseData() {
        return this.purchaseData;
    }

    public final String getDataSignature() {
        return this.dataSignature;
    }

    public final String getOrderReference() {
        return this.orderReference;
    }

    /* JADX WARN: Illegal instructions before constructor call */
    public SDKWebResponse(JSONObject jsonObject) {
        PurchaseData purchaseData;
        String str;
        Intrinsics.checkNotNullParameter(jsonObject, "jsonObject");
        int iOptInt = jsonObject.optInt("responseCode");
        String strOptString = jsonObject.optString(PURCHASE_DATA);
        if (strOptString == null) {
            purchaseData = null;
        } else if (strOptString.length() == 0) {
            purchaseData = null;
        } else {
            purchaseData = new PurchaseData(new JSONObject(strOptString));
        }
        String strOptString2 = jsonObject.optString(DATA_SIGNATURE);
        if (strOptString2 == null) {
            str = null;
        } else {
            String str2 = strOptString2;
            str = str2.length() == 0 ? null : str2;
        }
        String strOptString3 = jsonObject.optString(ORDER_REFERENCE);
        if (strOptString3 != null) {
            String str3 = strOptString3;
            str = str3.length() != 0 ? str3 : null;
        }
        this(iOptInt, purchaseData, str, str);
    }

    public SDKWebResponse(int i) {
        this(i, null, null, null);
    }

    public static /* synthetic */ SDKPaymentResponse toSDKPaymentResponse$default(SDKWebResponse sDKWebResponse, String str, int i, Object obj) {
        if ((i & 1) != 0) {
            str = null;
        }
        return sDKWebResponse.toSDKPaymentResponse(str);
    }

    public final SDKPaymentResponse toSDKPaymentResponse(String skuType) {
        return new SDKPaymentResponse(createActivityResultFromResponseCode(this.responseCode), createPaymentResponseBundle(skuType));
    }

    private final Intent createPaymentResponseBundle(String skuType) {
        Intent intent = new Intent();
        Logger.logDebug(Intrinsics.stringPlus("Putting RESPONSE_CODE_EXTRA with -> ", Integer.valueOf(getResponseCode())));
        PurchaseData purchaseData = getPurchaseData();
        Logger.logDebug(Intrinsics.stringPlus("Putting INAPP_PURCHASE_DATA with -> ", purchaseData == null ? null : purchaseData.toJson()));
        Logger.logDebug(Intrinsics.stringPlus("Putting INAPP_DATA_SIGNATURE with -> ", getDataSignature()));
        PurchaseData purchaseData2 = getPurchaseData();
        Logger.logDebug(Intrinsics.stringPlus("Putting INAPP_PURCHASE_ID with -> ", purchaseData2 != null ? purchaseData2.getPurchaseToken() : null));
        Logger.logDebug(Intrinsics.stringPlus("Putting ORDER_REFERENCE_EXTRA with -> ", getOrderReference()));
        intent.putExtra("RESPONSE_CODE", getResponseCode());
        PurchaseData purchaseData3 = getPurchaseData();
        if (purchaseData3 != null) {
            intent.putExtra("INAPP_PURCHASE_DATA", purchaseData3.toJson());
        }
        String dataSignature = getDataSignature();
        if (dataSignature != null) {
            intent.putExtra("INAPP_DATA_SIGNATURE", dataSignature);
        }
        PurchaseData purchaseData4 = getPurchaseData();
        if (purchaseData4 != null) {
            intent.putExtra(AppcoinsBillingConstants.INAPP_PURCHASE_ID, purchaseData4.getPurchaseToken());
        }
        String orderReference = getOrderReference();
        if (orderReference != null) {
            intent.putExtra(AppcoinsBillingConstants.ORDER_REFERENCE, orderReference);
        }
        if (skuType != null) {
            intent.putExtra(AppcoinsBillingConstants.SKU_TYPE, skuType);
        }
        return intent;
    }

    /* JADX INFO: compiled from: SDKWebResponse.kt */
    @Metadata(d1 = {"\u0000\u0014\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0010\u000e\n\u0002\b\u0004\b\u0082\u0003\u0018\u00002\u00020\u0001B\u0007\b\u0002¢\u0006\u0002\u0010\u0002R\u000e\u0010\u0003\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000R\u000e\u0010\u0005\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000R\u000e\u0010\u0006\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000R\u000e\u0010\u0007\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000¨\u0006\b"}, d2 = {"Lcom/appcoins/sdk/billing/listeners/SDKWebResponse$Companion;", "", "()V", "DATA_SIGNATURE", "", "ORDER_REFERENCE", "PURCHASE_DATA", "RESPONSE_CODE", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
    private static final class Companion {
        public /* synthetic */ Companion(DefaultConstructorMarker defaultConstructorMarker) {
            this();
        }

        private Companion() {
        }
    }
}
