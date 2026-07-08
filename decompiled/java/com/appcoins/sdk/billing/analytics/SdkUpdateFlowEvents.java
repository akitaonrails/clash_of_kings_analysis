package com.appcoins.sdk.billing.analytics;

import kotlin.Metadata;

/* JADX INFO: compiled from: AnalyticsContent.kt */
/* JADX INFO: loaded from: classes.dex */
@Metadata(d1 = {"\u0000\u0014\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0010\u000e\n\u0002\b\u0003\bÆ\u0002\u0018\u00002\u00020\u0001B\u0007\b\u0002¢\u0006\u0002\u0010\u0002R\u000e\u0010\u0003\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000R\u000e\u0010\u0005\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000R\u000e\u0010\u0006\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000¨\u0006\u0007"}, d2 = {"Lcom/appcoins/sdk/billing/analytics/SdkUpdateFlowEvents;", "", "()V", "SDK_APP_UPDATE_CLICK", "", "SDK_APP_UPDATE_DEEPLINK_IMPRESSION", "SDK_APP_UPDATE_IMPRESSION", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
public final class SdkUpdateFlowEvents {
    public static final SdkUpdateFlowEvents INSTANCE = new SdkUpdateFlowEvents();
    public static final String SDK_APP_UPDATE_CLICK = "sdk_app_update_click";
    public static final String SDK_APP_UPDATE_DEEPLINK_IMPRESSION = "sdk_app_update_deeplink_impression";
    public static final String SDK_APP_UPDATE_IMPRESSION = "sdk_app_update_impression";

    private SdkUpdateFlowEvents() {
    }
}
