package com.appcoins.sdk.billing.webpayment;

import android.webkit.JavascriptInterface;
import kotlin.Metadata;

/* JADX INFO: compiled from: SDKWebPaymentInterface.kt */
/* JADX INFO: loaded from: classes.dex */
@Metadata(d1 = {"\u0000\u001e\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u0002\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0010\u000b\n\u0002\b\u0003\bf\u0018\u00002\u00020\u0001J\u0012\u0010\u0002\u001a\u00020\u00032\b\u0010\u0004\u001a\u0004\u0018\u00010\u0005H'J\u0010\u0010\u0006\u001a\u00020\u00072\u0006\u0010\b\u001a\u00020\u0005H'J\u0010\u0010\t\u001a\u00020\u00072\u0006\u0010\b\u001a\u00020\u0005H'¨\u0006\n"}, d2 = {"Lcom/appcoins/sdk/billing/webpayment/SDKWebPaymentInterface;", "", "onPurchaseResult", "", "result", "", "openDeeplink", "", "url", "startExternalPayment", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
public interface SDKWebPaymentInterface {
    @JavascriptInterface
    void onPurchaseResult(String result);

    @JavascriptInterface
    boolean openDeeplink(String url);

    @JavascriptInterface
    boolean startExternalPayment(String url);
}
