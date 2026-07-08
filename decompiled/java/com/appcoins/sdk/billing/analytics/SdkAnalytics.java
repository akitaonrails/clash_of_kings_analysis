package com.appcoins.sdk.billing.analytics;

import com.appcoins.sdk.billing.analytics.manager.AnalyticsManager;
import com.facebook.gamingservices.cloudgaming.internal.SDKConstants;
import java.util.HashMap;
import java.util.Map;
import kotlin.Metadata;
import kotlin.collections.MapsKt;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: SdkAnalytics.kt */
/* JADX INFO: loaded from: classes.dex */
@Metadata(d1 = {"\u00008\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0010\u0002\n\u0000\n\u0002\u0010\u000e\n\u0002\b\t\n\u0002\u0010$\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0005\n\u0002\u0010\b\n\u0002\b\u001c\u0018\u0000 62\u00020\u0001:\u00016B\r\u0012\u0006\u0010\u0002\u001a\u00020\u0003¢\u0006\u0002\u0010\u0004J\u000e\u0010\u0005\u001a\u00020\u00062\u0006\u0010\u0007\u001a\u00020\bJ\u000e\u0010\t\u001a\u00020\u00062\u0006\u0010\n\u001a\u00020\bJ\u0006\u0010\u000b\u001a\u00020\u0006J\u0006\u0010\f\u001a\u00020\u0006J\u000e\u0010\r\u001a\u00020\u00062\u0006\u0010\u000e\u001a\u00020\bJ\u0006\u0010\u000f\u001a\u00020\u0006J.\u0010\u0010\u001a\u00020\u00062\u0014\b\u0002\u0010\u0011\u001a\u000e\u0012\u0004\u0012\u00020\b\u0012\u0004\u0012\u00020\u00010\u00122\u0006\u0010\u0013\u001a\u00020\b2\u0006\u0010\u0014\u001a\u00020\u0015H\u0002J\u000e\u0010\u0016\u001a\u00020\u00062\u0006\u0010\u0017\u001a\u00020\bJ\u0006\u0010\u0018\u001a\u00020\u0006J+\u0010\u0019\u001a\u00020\u00062\b\u0010\u001a\u001a\u0004\u0018\u00010\u001b2\b\u0010\u001c\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\u001d\u001a\u0004\u0018\u00010\b¢\u0006\u0002\u0010\u001eJ+\u0010\u001f\u001a\u00020\u00062\b\u0010\u001a\u001a\u0004\u0018\u00010\u001b2\b\u0010\u001c\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\u001d\u001a\u0004\u0018\u00010\b¢\u0006\u0002\u0010\u001eJ+\u0010 \u001a\u00020\u00062\b\u0010\u001a\u001a\u0004\u0018\u00010\u001b2\b\u0010\u001c\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\u001d\u001a\u0004\u0018\u00010\b¢\u0006\u0002\u0010\u001eJ+\u0010!\u001a\u00020\u00062\b\u0010\u001a\u001a\u0004\u0018\u00010\u001b2\b\u0010\u001c\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\u001d\u001a\u0004\u0018\u00010\b¢\u0006\u0002\u0010\u001eJ+\u0010\"\u001a\u00020\u00062\b\u0010\u001a\u001a\u0004\u0018\u00010\u001b2\b\u0010\u001c\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\u001d\u001a\u0004\u0018\u00010\b¢\u0006\u0002\u0010\u001eJ+\u0010#\u001a\u00020\u00062\b\u0010\u001a\u001a\u0004\u0018\u00010\u001b2\b\u0010\u001c\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\u001d\u001a\u0004\u0018\u00010\b¢\u0006\u0002\u0010\u001eJ\u0016\u0010$\u001a\u00020\u00062\u0006\u0010%\u001a\u00020\b2\u0006\u0010&\u001a\u00020\u001bJ\u001c\u0010'\u001a\u00020\u00062\u0006\u0010(\u001a\u00020\b2\n\b\u0002\u0010\u0017\u001a\u0004\u0018\u00010\bH\u0002J\u000e\u0010)\u001a\u00020\u00062\u0006\u0010*\u001a\u00020\bJ\u0016\u0010+\u001a\u00020\u00062\u0006\u0010,\u001a\u00020\b2\u0006\u0010\u001c\u001a\u00020\bJ\u000e\u0010-\u001a\u00020\u00062\u0006\u0010*\u001a\u00020\bJ\u0006\u0010.\u001a\u00020\u0006J\u0016\u0010/\u001a\u00020\u00062\u0006\u00100\u001a\u00020\b2\u0006\u0010\u0017\u001a\u00020\bJ\u000e\u00101\u001a\u00020\u00062\u0006\u0010\u0017\u001a\u00020\bJ\u0006\u00102\u001a\u00020\u0006J\u000e\u00103\u001a\u00020\u00062\u0006\u00104\u001a\u00020\bJ\u0006\u00105\u001a\u00020\u0006R\u000e\u0010\u0002\u001a\u00020\u0003X\u0082\u0004¢\u0006\u0002\n\u0000¨\u00067"}, d2 = {"Lcom/appcoins/sdk/billing/analytics/SdkAnalytics;", "", "analyticsManager", "Lcom/appcoins/sdk/billing/analytics/manager/AnalyticsManager;", "(Lcom/appcoins/sdk/billing/analytics/manager/AnalyticsManager;)V", "appUpdateClick", "", "updateAction", "", "appUpdateDeeplinkImpression", SDKConstants.PARAM_TOURNAMENTS_DEEPLINK, "appUpdateImpression", "downloadWalletAptoideImpression", "downloadWalletFallbackImpression", "storeType", "installWalletAptoideSuccess", "logEvent", "eventData", "", "eventName", "action", "Lcom/appcoins/sdk/billing/analytics/manager/AnalyticsManager$Action;", "sendAttributionRetryAttemptEvent", "failureMessage", "sendBackendGuestUidGenerationFailedEvent", "sendCallBackendAppVersionEvent", "responseCode", "", "responseMessage", "errorMessage", "(Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/String;)V", "sendCallBackendAttributionEvent", "sendCallBackendPayflowEvent", "sendCallBackendReferralDeeplinkEvent", "sendCallBackendStoreLinkEvent", "sendCallBackendWebPaymentUrlEvent", "sendCallBindServiceFailEvent", "payflowMethod", "priority", "sendEmptyUnexpectedFailureEvent", "failureType", "sendPurchaseIntentEvent", "skuName", "sendPurchaseStatusEvent", "paymentStatus", "sendPurchaseViaWebEvent", "sendStartConnectionEvent", "sendUnsuccessfulBackendRequestEvent", "endpoint", "sendUnsuccessfulWebViewResultEvent", "sendWebPaymentUrlNotGeneratedEvent", "walletInstallClick", "installAction", "walletInstallImpression", "Companion", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
public final class SdkAnalytics {
    private static final String EVENT_CONTEXT = "AnalyticsSDK";
    private final AnalyticsManager analyticsManager;

    public SdkAnalytics(AnalyticsManager analyticsManager) {
        Intrinsics.checkNotNullParameter(analyticsManager, "analyticsManager");
        this.analyticsManager = analyticsManager;
    }

    public final void sendStartConnectionEvent() {
        logEvent$default(this, null, SdkAnalyticsEvents.SDK_START_CONNECTION, AnalyticsManager.Action.IMPRESSION, 1, null);
    }

    public final void sendPurchaseIntentEvent(String skuName) {
        Intrinsics.checkNotNullParameter(skuName, "skuName");
        HashMap map = new HashMap();
        map.put(AnalyticsLabels.SKU_NAME, skuName);
        logEvent(map, SdkAnalyticsEvents.SDK_IAP_PURCHASE_INTENT_START, AnalyticsManager.Action.CLICK);
    }

    public final void sendPurchaseViaWebEvent(String skuName) {
        Intrinsics.checkNotNullParameter(skuName, "skuName");
        HashMap map = new HashMap();
        map.put(AnalyticsLabels.SKU_NAME, skuName);
        logEvent(map, SdkAnalyticsEvents.SDK_WEB_PAYMENT_IMPRESSION, AnalyticsManager.Action.IMPRESSION);
    }

    public static /* synthetic */ void sendCallBackendPayflowEvent$default(SdkAnalytics sdkAnalytics, Integer num, String str, String str2, int i, Object obj) {
        if ((i & 4) != 0) {
            str2 = null;
        }
        sdkAnalytics.sendCallBackendPayflowEvent(num, str, str2);
    }

    public final void sendCallBackendPayflowEvent(Integer responseCode, String responseMessage, String errorMessage) {
        String string;
        HashMap map = new HashMap();
        if (responseCode == null || (string = responseCode.toString()) == null) {
            string = "";
        }
        map.put(AnalyticsLabels.BACKEND_RESPONSE_CODE, string);
        if (responseMessage == null) {
            responseMessage = "";
        }
        map.put(AnalyticsLabels.BACKEND_RESPONSE_MESSAGE, responseMessage);
        if (errorMessage == null) {
            errorMessage = "";
        }
        map.put("error_message", errorMessage);
        logEvent(map, SdkBackendPayflowEvents.SDK_CALL_BACKEND_PAYFLOW, AnalyticsManager.Action.IMPRESSION);
    }

    public static /* synthetic */ void sendCallBackendWebPaymentUrlEvent$default(SdkAnalytics sdkAnalytics, Integer num, String str, String str2, int i, Object obj) {
        if ((i & 4) != 0) {
            str2 = null;
        }
        sdkAnalytics.sendCallBackendWebPaymentUrlEvent(num, str, str2);
    }

    public final void sendCallBackendWebPaymentUrlEvent(Integer responseCode, String responseMessage, String errorMessage) {
        String string;
        HashMap map = new HashMap();
        if (responseCode == null || (string = responseCode.toString()) == null) {
            string = "";
        }
        map.put(AnalyticsLabels.BACKEND_RESPONSE_CODE, string);
        if (responseMessage == null) {
            responseMessage = "";
        }
        map.put(AnalyticsLabels.BACKEND_RESPONSE_MESSAGE, responseMessage);
        if (errorMessage == null) {
            errorMessage = "";
        }
        map.put("error_message", errorMessage);
        logEvent(map, SdkBackendPayflowEvents.SDK_CALL_BACKEND_WEB_PAYMENT_URL, AnalyticsManager.Action.IMPRESSION);
    }

    public static /* synthetic */ void sendCallBackendAttributionEvent$default(SdkAnalytics sdkAnalytics, Integer num, String str, String str2, int i, Object obj) {
        if ((i & 4) != 0) {
            str2 = null;
        }
        sdkAnalytics.sendCallBackendAttributionEvent(num, str, str2);
    }

    public final void sendCallBackendAttributionEvent(Integer responseCode, String responseMessage, String errorMessage) {
        String string;
        HashMap map = new HashMap();
        if (responseCode == null || (string = responseCode.toString()) == null) {
            string = "";
        }
        map.put(AnalyticsLabels.BACKEND_RESPONSE_CODE, string);
        if (responseMessage == null) {
            responseMessage = "";
        }
        map.put(AnalyticsLabels.BACKEND_RESPONSE_MESSAGE, responseMessage);
        if (errorMessage == null) {
            errorMessage = "";
        }
        map.put("error_message", errorMessage);
        logEvent(map, SdkBackendPayflowEvents.SDK_CALL_BACKEND_ATTRIBUTION, AnalyticsManager.Action.IMPRESSION);
    }

    public static /* synthetic */ void sendCallBackendAppVersionEvent$default(SdkAnalytics sdkAnalytics, Integer num, String str, String str2, int i, Object obj) {
        if ((i & 4) != 0) {
            str2 = null;
        }
        sdkAnalytics.sendCallBackendAppVersionEvent(num, str, str2);
    }

    public final void sendCallBackendAppVersionEvent(Integer responseCode, String responseMessage, String errorMessage) {
        String string;
        HashMap map = new HashMap();
        if (responseCode == null || (string = responseCode.toString()) == null) {
            string = "";
        }
        map.put(AnalyticsLabels.BACKEND_RESPONSE_CODE, string);
        if (responseMessage == null) {
            responseMessage = "";
        }
        map.put(AnalyticsLabels.BACKEND_RESPONSE_MESSAGE, responseMessage);
        if (errorMessage == null) {
            errorMessage = "";
        }
        map.put("error_message", errorMessage);
        logEvent(map, SdkBackendPayflowEvents.SDK_CALL_BACKEND_APP_VERSION, AnalyticsManager.Action.IMPRESSION);
    }

    public static /* synthetic */ void sendCallBackendStoreLinkEvent$default(SdkAnalytics sdkAnalytics, Integer num, String str, String str2, int i, Object obj) {
        if ((i & 4) != 0) {
            str2 = null;
        }
        sdkAnalytics.sendCallBackendStoreLinkEvent(num, str, str2);
    }

    public final void sendCallBackendStoreLinkEvent(Integer responseCode, String responseMessage, String errorMessage) {
        String string;
        HashMap map = new HashMap();
        if (responseCode == null || (string = responseCode.toString()) == null) {
            string = "";
        }
        map.put(AnalyticsLabels.BACKEND_RESPONSE_CODE, string);
        if (responseMessage == null) {
            responseMessage = "";
        }
        map.put(AnalyticsLabels.BACKEND_RESPONSE_MESSAGE, responseMessage);
        if (errorMessage == null) {
            errorMessage = "";
        }
        map.put("error_message", errorMessage);
        logEvent(map, SdkBackendPayflowEvents.SDK_CALL_BACKEND_STORE_LINK, AnalyticsManager.Action.IMPRESSION);
    }

    public static /* synthetic */ void sendCallBackendReferralDeeplinkEvent$default(SdkAnalytics sdkAnalytics, Integer num, String str, String str2, int i, Object obj) {
        if ((i & 4) != 0) {
            str2 = null;
        }
        sdkAnalytics.sendCallBackendReferralDeeplinkEvent(num, str, str2);
    }

    public final void sendCallBackendReferralDeeplinkEvent(Integer responseCode, String responseMessage, String errorMessage) {
        String string;
        HashMap map = new HashMap();
        if (responseCode == null || (string = responseCode.toString()) == null) {
            string = "";
        }
        map.put(AnalyticsLabels.BACKEND_RESPONSE_CODE, string);
        if (responseMessage == null) {
            responseMessage = "";
        }
        map.put(AnalyticsLabels.BACKEND_RESPONSE_MESSAGE, responseMessage);
        if (errorMessage == null) {
            errorMessage = "";
        }
        map.put("error_message", errorMessage);
        logEvent(map, SdkBackendPayflowEvents.SDK_CALL_BACKEND_REFERRAL_DEEPLINK, AnalyticsManager.Action.IMPRESSION);
    }

    public final void sendCallBindServiceFailEvent(String payflowMethod, int priority) {
        Intrinsics.checkNotNullParameter(payflowMethod, "payflowMethod");
        HashMap map = new HashMap();
        map.put(AnalyticsLabels.BIND_SERVICE_METHOD, payflowMethod);
        map.put("priority", Integer.valueOf(priority));
        logEvent(map, SdkBackendPayflowEvents.SDK_CALL_BINDSERVICE_FAIL, AnalyticsManager.Action.IMPRESSION);
    }

    public final void walletInstallImpression() {
        logEvent$default(this, null, SdkInstallFlowEvents.SDK_WALLET_INSTALL_IMPRESSION, AnalyticsManager.Action.IMPRESSION, 1, null);
    }

    public final void walletInstallClick(String installAction) {
        Intrinsics.checkNotNullParameter(installAction, "installAction");
        HashMap map = new HashMap();
        map.put(AnalyticsLabels.INSTALL_ACTION, installAction);
        logEvent(map, SdkInstallFlowEvents.SDK_WALLET_INSTALL_CLICK, AnalyticsManager.Action.CLICK);
    }

    public final void downloadWalletAptoideImpression() {
        logEvent$default(this, null, SdkInstallFlowEvents.SDK_DOWNLOAD_WALLET_VANILLA_IMPRESSION, AnalyticsManager.Action.IMPRESSION, 1, null);
    }

    public final void downloadWalletFallbackImpression(String storeType) {
        Intrinsics.checkNotNullParameter(storeType, "storeType");
        HashMap map = new HashMap();
        map.put(AnalyticsLabels.STORE_TYPE, storeType);
        logEvent(map, SdkInstallFlowEvents.SDK_DOWNLOAD_WALLET_FALLBACK_IMPRESSION, AnalyticsManager.Action.IMPRESSION);
    }

    public final void installWalletAptoideSuccess() {
        logEvent$default(this, null, SdkInstallFlowEvents.SDK_INSTALL_WALLET_FEEDBACK, AnalyticsManager.Action.IMPRESSION, 1, null);
    }

    public final void appUpdateDeeplinkImpression(String deeplink) {
        Intrinsics.checkNotNullParameter(deeplink, "deeplink");
        new HashMap().put(AnalyticsLabels.APP_UPDATE_DEEPLINK, deeplink);
        logEvent$default(this, null, SdkUpdateFlowEvents.SDK_APP_UPDATE_DEEPLINK_IMPRESSION, AnalyticsManager.Action.IMPRESSION, 1, null);
    }

    public final void appUpdateImpression() {
        logEvent$default(this, null, SdkUpdateFlowEvents.SDK_APP_UPDATE_IMPRESSION, AnalyticsManager.Action.IMPRESSION, 1, null);
    }

    public final void appUpdateClick(String updateAction) {
        Intrinsics.checkNotNullParameter(updateAction, "updateAction");
        HashMap map = new HashMap();
        map.put(AnalyticsLabels.APP_UPDATE_ACTION, updateAction);
        logEvent(map, SdkUpdateFlowEvents.SDK_APP_UPDATE_CLICK, AnalyticsManager.Action.CLICK);
    }

    public final void sendPurchaseStatusEvent(String paymentStatus, String responseMessage) {
        Intrinsics.checkNotNullParameter(paymentStatus, "paymentStatus");
        Intrinsics.checkNotNullParameter(responseMessage, "responseMessage");
        HashMap map = new HashMap();
        map.put("status", paymentStatus);
        map.put(AnalyticsLabels.PAYMENT_STATUS_MESSAGE, responseMessage);
        logEvent(map, SdkAnalyticsEvents.SDK_IAP_PAYMENT_STATUS_FEEDBACK, AnalyticsManager.Action.CLICK);
    }

    public final void sendAttributionRetryAttemptEvent(String failureMessage) {
        Intrinsics.checkNotNullParameter(failureMessage, "failureMessage");
        sendEmptyUnexpectedFailureEvent(SdkAnalyticsFailureLabels.ATTRIBUTION_RETRY_ATTEMPT, failureMessage);
    }

    public final void sendUnsuccessfulWebViewResultEvent(String failureMessage) {
        Intrinsics.checkNotNullParameter(failureMessage, "failureMessage");
        sendEmptyUnexpectedFailureEvent(SdkAnalyticsFailureLabels.SDK_WEB_VIEW_RESULT_FAILED, failureMessage);
    }

    public final void sendWebPaymentUrlNotGeneratedEvent() {
        sendEmptyUnexpectedFailureEvent$default(this, SdkAnalyticsFailureLabels.SDK_WEB_PAYMENT_URL_GENERATION_FAILED, null, 2, null);
    }

    public final void sendBackendGuestUidGenerationFailedEvent() {
        sendEmptyUnexpectedFailureEvent$default(this, SdkAnalyticsFailureLabels.SDK_BACKEND_GUEST_UID_GENERATION_FAILED, null, 2, null);
    }

    public final void sendUnsuccessfulBackendRequestEvent(String endpoint, String failureMessage) {
        Intrinsics.checkNotNullParameter(endpoint, "endpoint");
        Intrinsics.checkNotNullParameter(failureMessage, "failureMessage");
        sendEmptyUnexpectedFailureEvent(SdkAnalyticsFailureLabels.SDK_BACKEND_REQUEST_FAILED, "Failed to make request to the endpoint - " + endpoint + ". Cause - " + failureMessage);
    }

    static /* synthetic */ void sendEmptyUnexpectedFailureEvent$default(SdkAnalytics sdkAnalytics, String str, String str2, int i, Object obj) {
        if ((i & 2) != 0) {
            str2 = null;
        }
        sdkAnalytics.sendEmptyUnexpectedFailureEvent(str, str2);
    }

    private final void sendEmptyUnexpectedFailureEvent(String failureType, String failureMessage) {
        HashMap map = new HashMap();
        map.put(AnalyticsLabels.FAILURE_TYPE, failureType);
        if (failureMessage != null) {
            map.put(AnalyticsLabels.FAILURE_MESSAGE, failureMessage);
        }
        logEvent(map, SdkAnalyticsEvents.SDK_UNEXPECTED_FAILURE, AnalyticsManager.Action.ERROR);
    }

    /* JADX WARN: Multi-variable type inference failed */
    static /* synthetic */ void logEvent$default(SdkAnalytics sdkAnalytics, Map map, String str, AnalyticsManager.Action action, int i, Object obj) {
        if ((i & 1) != 0) {
            map = MapsKt.emptyMap();
        }
        sdkAnalytics.logEvent(map, str, action);
    }

    private final void logEvent(Map<String, ? extends Object> eventData, String eventName, AnalyticsManager.Action action) {
        this.analyticsManager.logEvent(eventData, eventName, action, EVENT_CONTEXT);
    }
}
