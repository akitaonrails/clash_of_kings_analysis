package com.appcoins.sdk.billing.analytics;

import kotlin.Metadata;

/* JADX INFO: compiled from: AnalyticsContent.kt */
/* JADX INFO: loaded from: classes.dex */
@Metadata(d1 = {"\u0000\u0014\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0010\u000e\n\u0002\b\u0005\bÆ\u0002\u0018\u00002\u00020\u0001B\u0007\b\u0002¢\u0006\u0002\u0010\u0002R\u000e\u0010\u0003\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000R\u000e\u0010\u0005\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000R\u000e\u0010\u0006\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000R\u000e\u0010\u0007\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000R\u000e\u0010\b\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000¨\u0006\t"}, d2 = {"Lcom/appcoins/sdk/billing/analytics/SdkInstallFlowEvents;", "", "()V", "SDK_DOWNLOAD_WALLET_FALLBACK_IMPRESSION", "", "SDK_DOWNLOAD_WALLET_VANILLA_IMPRESSION", "SDK_INSTALL_WALLET_FEEDBACK", "SDK_WALLET_INSTALL_CLICK", "SDK_WALLET_INSTALL_IMPRESSION", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
public final class SdkInstallFlowEvents {
    public static final SdkInstallFlowEvents INSTANCE = new SdkInstallFlowEvents();
    public static final String SDK_DOWNLOAD_WALLET_FALLBACK_IMPRESSION = "sdk_download_wallet_fallback_impression";
    public static final String SDK_DOWNLOAD_WALLET_VANILLA_IMPRESSION = "sdk_download_wallet_vanilla_impression";
    public static final String SDK_INSTALL_WALLET_FEEDBACK = "sdk_install_wallet_feedback";
    public static final String SDK_WALLET_INSTALL_CLICK = "sdk_wallet_install_click";
    public static final String SDK_WALLET_INSTALL_IMPRESSION = "sdk_wallet_install_impression";

    private SdkInstallFlowEvents() {
    }
}
