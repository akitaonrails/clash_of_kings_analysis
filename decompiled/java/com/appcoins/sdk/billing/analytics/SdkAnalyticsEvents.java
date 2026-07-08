package com.appcoins.sdk.billing.analytics;

import kotlin.Metadata;

/* JADX INFO: compiled from: AnalyticsContent.kt */
/* JADX INFO: loaded from: classes.dex */
@Metadata(d1 = {"\u0000\u0014\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0010\u000e\n\u0002\b\u0005\bÆ\u0002\u0018\u00002\u00020\u0001B\u0007\b\u0002¢\u0006\u0002\u0010\u0002R\u000e\u0010\u0003\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000R\u000e\u0010\u0005\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000R\u000e\u0010\u0006\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000R\u000e\u0010\u0007\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000R\u000e\u0010\b\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000¨\u0006\t"}, d2 = {"Lcom/appcoins/sdk/billing/analytics/SdkAnalyticsEvents;", "", "()V", "SDK_IAP_PAYMENT_STATUS_FEEDBACK", "", "SDK_IAP_PURCHASE_INTENT_START", "SDK_START_CONNECTION", "SDK_UNEXPECTED_FAILURE", "SDK_WEB_PAYMENT_IMPRESSION", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
public final class SdkAnalyticsEvents {
    public static final SdkAnalyticsEvents INSTANCE = new SdkAnalyticsEvents();
    public static final String SDK_IAP_PAYMENT_STATUS_FEEDBACK = "sdk_iap_payment_status_feedback";
    public static final String SDK_IAP_PURCHASE_INTENT_START = "sdk_iap_purchase_intent_click";
    public static final String SDK_START_CONNECTION = "sdk_start_connection";
    public static final String SDK_UNEXPECTED_FAILURE = "sdk_unexpected_failure";
    public static final String SDK_WEB_PAYMENT_IMPRESSION = "sdk_web_payment_impression";

    private SdkAnalyticsEvents() {
    }
}
