package com.appcoins.sdk.billing.webpayment;

import androidx.work.WorkRequest;
import com.appcoins.sdk.billing.BillingFlowParams;
import com.appcoins.sdk.billing.helpers.WalletUtils;
import com.appcoins.sdk.billing.listeners.PurchaseData;
import com.appcoins.sdk.billing.payflow.PaymentFlowMethod;
import com.appcoins.sdk.billing.service.BdsService;
import com.appcoins.sdk.billing.service.RequestResponse;
import com.appcoins.sdk.billing.service.ServiceResponseListener;
import com.appcoins.sdk.billing.utils.ServiceUtils;
import com.appcoins.sdk.core.logger.Logger;
import java.util.Collection;
import java.util.LinkedHashMap;
import java.util.Locale;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.TimeUnit;
import kotlin.Metadata;
import kotlin.collections.CollectionsKt;
import kotlin.collections.MapsKt;
import kotlin.jvm.internal.Intrinsics;
import kotlin.jvm.internal.Ref;

/* JADX INFO: compiled from: WebPaymentRepository.kt */
/* JADX INFO: loaded from: classes.dex */
@Metadata(d1 = {"\u0000,\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0010\u000e\n\u0002\b\u0005\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\u0018\u00002\u00020\u0001B\r\u0012\u0006\u0010\u0002\u001a\u00020\u0003¢\u0006\u0002\u0010\u0004J8\u0010\u0005\u001a\u0004\u0018\u00010\u00062\u0006\u0010\u0007\u001a\u00020\u00062\b\u0010\b\u001a\u0004\u0018\u00010\u00062\b\u0010\t\u001a\u0004\u0018\u00010\u00062\b\u0010\n\u001a\u0004\u0018\u00010\u00062\b\u0010\u000b\u001a\u0004\u0018\u00010\fJ\u0010\u0010\r\u001a\u00020\u000e2\u0006\u0010\u000f\u001a\u00020\u0010H\u0002R\u000e\u0010\u0002\u001a\u00020\u0003X\u0082\u0004¢\u0006\u0002\n\u0000¨\u0006\u0011"}, d2 = {"Lcom/appcoins/sdk/billing/webpayment/WebPaymentRepository;", "", "bdsService", "Lcom/appcoins/sdk/billing/service/BdsService;", "(Lcom/appcoins/sdk/billing/service/BdsService;)V", "getWebPaymentUrl", "", PurchaseData.PACKAGE_NAME, "locale", "oemId", "walletId", "billingFlowParams", "Lcom/appcoins/sdk/billing/BillingFlowParams;", "waitForCountDown", "", "countDownLatch", "Ljava/util/concurrent/CountDownLatch;", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
public final class WebPaymentRepository {
    private final BdsService bdsService;

    public WebPaymentRepository(BdsService bdsService) {
        Intrinsics.checkNotNullParameter(bdsService, "bdsService");
        this.bdsService = bdsService;
    }

    /* JADX WARN: Multi-variable type inference failed */
    public final String getWebPaymentUrl(String packageName, String locale, String oemId, String walletId, BillingFlowParams billingFlowParams) {
        Intrinsics.checkNotNullParameter(packageName, "packageName");
        final CountDownLatch countDownLatch = new CountDownLatch(1);
        final Ref.ObjectRef objectRef = new Ref.ObjectRef();
        String paymentFlowFromPayflowMethod = PaymentFlowMethod.INSTANCE.getPaymentFlowFromPayflowMethod(CollectionsKt.toMutableList((Collection) WalletUtils.INSTANCE.getPaymentFlowMethods()));
        LinkedHashMap linkedHashMap = new LinkedHashMap();
        linkedHashMap.put("package", packageName);
        linkedHashMap.put("sdk_vercode", "136");
        if (locale != null) {
            linkedHashMap.put("locale", locale);
        }
        if (oemId != null) {
            linkedHashMap.put("oemid", oemId);
        }
        if (walletId != null) {
            linkedHashMap.put("guest_id", walletId);
        }
        if (billingFlowParams != null) {
            String sku = billingFlowParams.getSku();
            if (sku != null) {
                linkedHashMap.put("sku", sku);
            }
            String developerPayload = billingFlowParams.getDeveloperPayload();
            if (developerPayload != null) {
                linkedHashMap.put("metadata", developerPayload);
            }
            String orderReference = billingFlowParams.getOrderReference();
            if (orderReference != null) {
                linkedHashMap.put("order_id", orderReference);
            }
        }
        if (paymentFlowFromPayflowMethod != null) {
            linkedHashMap.put("payment_flow", paymentFlowFromPayflowMethod);
        }
        String language = Locale.getDefault().getLanguage();
        Intrinsics.checkNotNullExpressionValue(language, "getDefault().language");
        linkedHashMap.put("lang_code", language);
        String paymentUrlVersionFromPayflowMethod = PaymentFlowMethod.INSTANCE.getPaymentUrlVersionFromPayflowMethod(CollectionsKt.toMutableList((Collection) WalletUtils.INSTANCE.getPaymentFlowMethods()));
        ServiceResponseListener serviceResponseListener = new ServiceResponseListener() { // from class: com.appcoins.sdk.billing.webpayment.WebPaymentRepository$$ExternalSyntheticLambda0
            @Override // com.appcoins.sdk.billing.service.ServiceResponseListener
            public final void onResponseReceived(RequestResponse requestResponse) {
                WebPaymentRepository.m305getWebPaymentUrl$lambda9(countDownLatch, objectRef, requestResponse);
            }
        };
        this.bdsService.makeRequest("/" + ((Object) paymentUrlVersionFromPayflowMethod) + "/payment_url", "GET", CollectionsKt.emptyList(), linkedHashMap, MapsKt.emptyMap(), MapsKt.emptyMap(), serviceResponseListener);
        waitForCountDown(countDownLatch);
        return (String) objectRef.element;
    }

    /* JADX INFO: Access modifiers changed from: private */
    /* JADX WARN: Type inference failed for: r4v2, types: [T, java.lang.String] */
    /* JADX INFO: renamed from: getWebPaymentUrl$lambda-9, reason: not valid java name */
    public static final void m305getWebPaymentUrl$lambda9(CountDownLatch countDownLatch, Ref.ObjectRef webPaymentUrl, RequestResponse requestResponse) {
        Intrinsics.checkNotNullParameter(countDownLatch, "$countDownLatch");
        Intrinsics.checkNotNullParameter(webPaymentUrl, "$webPaymentUrl");
        WebPaymentResponseMapper webPaymentResponseMapper = new WebPaymentResponseMapper();
        Intrinsics.checkNotNullExpressionValue(requestResponse, "requestResponse");
        WebPaymentResponse map = webPaymentResponseMapper.map(requestResponse);
        Integer responseCode = map.getResponseCode();
        if (responseCode != null && ServiceUtils.isSuccess(responseCode.intValue())) {
            webPaymentUrl.element = map.getWebPaymentUrl();
        }
        countDownLatch.countDown();
    }

    private final void waitForCountDown(CountDownLatch countDownLatch) {
        try {
            countDownLatch.await(WorkRequest.DEFAULT_BACKOFF_DELAY_MILLIS, TimeUnit.MILLISECONDS);
        } catch (InterruptedException e) {
            Logger.logError(Intrinsics.stringPlus("Timeout for WebPaymentUrl request: ", e));
        }
    }
}
