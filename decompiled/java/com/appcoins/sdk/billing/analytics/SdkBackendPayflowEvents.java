package com.appcoins.sdk.billing.analytics;

import kotlin.Metadata;

/* JADX INFO: compiled from: AnalyticsContent.kt */
/* JADX INFO: loaded from: classes.dex */
@Metadata(d1 = {"\u0000\u0014\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0010\u000e\n\u0002\b\u0007\bÆ\u0002\u0018\u00002\u00020\u0001B\u0007\b\u0002¢\u0006\u0002\u0010\u0002R\u000e\u0010\u0003\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000R\u000e\u0010\u0005\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000R\u000e\u0010\u0006\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000R\u000e\u0010\u0007\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000R\u000e\u0010\b\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000R\u000e\u0010\t\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000R\u000e\u0010\n\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000¨\u0006\u000b"}, d2 = {"Lcom/appcoins/sdk/billing/analytics/SdkBackendPayflowEvents;", "", "()V", "SDK_CALL_BACKEND_APP_VERSION", "", "SDK_CALL_BACKEND_ATTRIBUTION", "SDK_CALL_BACKEND_PAYFLOW", "SDK_CALL_BACKEND_REFERRAL_DEEPLINK", "SDK_CALL_BACKEND_STORE_LINK", "SDK_CALL_BACKEND_WEB_PAYMENT_URL", "SDK_CALL_BINDSERVICE_FAIL", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
public final class SdkBackendPayflowEvents {
    public static final SdkBackendPayflowEvents INSTANCE = new SdkBackendPayflowEvents();
    public static final String SDK_CALL_BACKEND_APP_VERSION = "sdk_call_backend_app_version_response";
    public static final String SDK_CALL_BACKEND_ATTRIBUTION = "sdk_call_backend_attribution_response";
    public static final String SDK_CALL_BACKEND_PAYFLOW = "sdk_call_backend_payflow_response";
    public static final String SDK_CALL_BACKEND_REFERRAL_DEEPLINK = "sdk_call_backend_referral_deeplink_response";
    public static final String SDK_CALL_BACKEND_STORE_LINK = "sdk_call_backend_store_link_response";
    public static final String SDK_CALL_BACKEND_WEB_PAYMENT_URL = "sdk_call_backend_web_payment_url";
    public static final String SDK_CALL_BINDSERVICE_FAIL = "sdk_call_bindservice_fail";

    private SdkBackendPayflowEvents() {
    }
}
