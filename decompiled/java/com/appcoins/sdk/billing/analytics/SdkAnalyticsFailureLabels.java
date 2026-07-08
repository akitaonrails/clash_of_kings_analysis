package com.appcoins.sdk.billing.analytics;

import kotlin.Metadata;

/* JADX INFO: compiled from: AnalyticsContent.kt */
/* JADX INFO: loaded from: classes.dex */
@Metadata(d1 = {"\u0000\u0014\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0010\u000e\n\u0002\b\u0005\bÆ\u0002\u0018\u00002\u00020\u0001B\u0007\b\u0002¢\u0006\u0002\u0010\u0002R\u000e\u0010\u0003\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000R\u000e\u0010\u0005\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000R\u000e\u0010\u0006\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000R\u000e\u0010\u0007\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000R\u000e\u0010\b\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000¨\u0006\t"}, d2 = {"Lcom/appcoins/sdk/billing/analytics/SdkAnalyticsFailureLabels;", "", "()V", "ATTRIBUTION_RETRY_ATTEMPT", "", "SDK_BACKEND_GUEST_UID_GENERATION_FAILED", "SDK_BACKEND_REQUEST_FAILED", "SDK_WEB_PAYMENT_URL_GENERATION_FAILED", "SDK_WEB_VIEW_RESULT_FAILED", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
public final class SdkAnalyticsFailureLabels {
    public static final String ATTRIBUTION_RETRY_ATTEMPT = "attribution_retry_attempt";
    public static final SdkAnalyticsFailureLabels INSTANCE = new SdkAnalyticsFailureLabels();
    public static final String SDK_BACKEND_GUEST_UID_GENERATION_FAILED = "sdk_backend_guest_uid_generation_failed";
    public static final String SDK_BACKEND_REQUEST_FAILED = "sdk_backend_request_failed";
    public static final String SDK_WEB_PAYMENT_URL_GENERATION_FAILED = "sdk_web_payment_url_generation_failed";
    public static final String SDK_WEB_VIEW_RESULT_FAILED = "sdk_web_view_result_failed";

    private SdkAnalyticsFailureLabels() {
    }
}
