package com.appcoins.sdk.billing.analytics;

import kotlin.Metadata;

/* JADX INFO: compiled from: AnalyticsContent.kt */
/* JADX INFO: loaded from: classes.dex */
@Metadata(d1 = {"\u0000\u0014\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0010\u000e\n\u0002\b\u000e\bÆ\u0002\u0018\u00002\u00020\u0001B\u0007\b\u0002¢\u0006\u0002\u0010\u0002R\u000e\u0010\u0003\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000R\u000e\u0010\u0005\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000R\u000e\u0010\u0006\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000R\u000e\u0010\u0007\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000R\u000e\u0010\b\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000R\u000e\u0010\t\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000R\u000e\u0010\n\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000R\u000e\u0010\u000b\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000R\u000e\u0010\f\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000R\u000e\u0010\r\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000R\u000e\u0010\u000e\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000R\u000e\u0010\u000f\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000R\u000e\u0010\u0010\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000R\u000e\u0010\u0011\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000¨\u0006\u0012"}, d2 = {"Lcom/appcoins/sdk/billing/analytics/AnalyticsLabels;", "", "()V", "APP_UPDATE_ACTION", "", "APP_UPDATE_DEEPLINK", "BACKEND_ERROR_MESSAGE", "BACKEND_RESPONSE_CODE", "BACKEND_RESPONSE_MESSAGE", "BIND_SERVICE_METHOD", "BIND_SERVICE_PRIORITY", "FAILURE_MESSAGE", "FAILURE_TYPE", "INSTALL_ACTION", "PAYMENT_STATUS", "PAYMENT_STATUS_MESSAGE", "SKU_NAME", "STORE_TYPE", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
public final class AnalyticsLabels {
    public static final String APP_UPDATE_ACTION = "app_update_action";
    public static final String APP_UPDATE_DEEPLINK = "app_update_deeplink";
    public static final String BACKEND_ERROR_MESSAGE = "error_message";
    public static final String BACKEND_RESPONSE_CODE = "response_code";
    public static final String BACKEND_RESPONSE_MESSAGE = "response_message";
    public static final String BIND_SERVICE_METHOD = "bind_service";
    public static final String BIND_SERVICE_PRIORITY = "priority";
    public static final String FAILURE_MESSAGE = "failure_message";
    public static final String FAILURE_TYPE = "failure_type";
    public static final String INSTALL_ACTION = "wallet_install_action";
    public static final AnalyticsLabels INSTANCE = new AnalyticsLabels();
    public static final String PAYMENT_STATUS = "status";
    public static final String PAYMENT_STATUS_MESSAGE = "status_message";
    public static final String SKU_NAME = "sku_name";
    public static final String STORE_TYPE = "store_type";

    private AnalyticsLabels() {
    }
}
