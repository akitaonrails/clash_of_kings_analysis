package com.appcoins.sdk.billing.repositories;

import androidx.work.WorkRequest;
import com.appcoins.sdk.billing.analytics.AnalyticsSuperLabels;
import com.appcoins.sdk.billing.listeners.PurchaseData;
import com.appcoins.sdk.billing.mappers.AttributionResponse;
import com.appcoins.sdk.billing.mappers.AttributionResponseMapper;
import com.appcoins.sdk.billing.service.BdsService;
import com.appcoins.sdk.billing.service.RequestResponse;
import com.appcoins.sdk.billing.service.ServiceResponseListener;
import com.appcoins.sdk.billing.utils.ServiceUtils;
import com.appcoins.sdk.core.logger.Logger;
import java.util.LinkedHashMap;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.TimeUnit;
import kotlin.Metadata;
import kotlin.collections.CollectionsKt;
import kotlin.collections.MapsKt;
import kotlin.jvm.internal.Intrinsics;
import kotlin.jvm.internal.Ref;

/* JADX INFO: compiled from: AttributionRepository.kt */
/* JADX INFO: loaded from: classes.dex */
@Metadata(d1 = {"\u00002\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0003\n\u0002\u0010\t\n\u0000\n\u0002\u0010\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\u0018\u00002\u00020\u0001B\r\u0012\u0006\u0010\u0002\u001a\u00020\u0003¢\u0006\u0002\u0010\u0004J,\u0010\u0005\u001a\u0004\u0018\u00010\u00062\u0006\u0010\u0007\u001a\u00020\b2\b\u0010\t\u001a\u0004\u0018\u00010\b2\b\u0010\n\u001a\u0004\u0018\u00010\b2\u0006\u0010\u000b\u001a\u00020\fJ\u0010\u0010\r\u001a\u00020\u000e2\u0006\u0010\u000f\u001a\u00020\u0010H\u0002R\u000e\u0010\u0002\u001a\u00020\u0003X\u0082\u0004¢\u0006\u0002\n\u0000¨\u0006\u0011"}, d2 = {"Lcom/appcoins/sdk/billing/repositories/AttributionRepository;", "", "bdsService", "Lcom/appcoins/sdk/billing/service/BdsService;", "(Lcom/appcoins/sdk/billing/service/BdsService;)V", "getAttributionForUser", "Lcom/appcoins/sdk/billing/mappers/AttributionResponse;", PurchaseData.PACKAGE_NAME, "", "oemId", "guestWalletId", "initialAttributionTimestamp", "", "waitForCountDown", "", "countDownLatch", "Ljava/util/concurrent/CountDownLatch;", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
public final class AttributionRepository {
    private final BdsService bdsService;

    public AttributionRepository(BdsService bdsService) {
        Intrinsics.checkNotNullParameter(bdsService, "bdsService");
        this.bdsService = bdsService;
    }

    /* JADX WARN: Multi-variable type inference failed */
    public final AttributionResponse getAttributionForUser(String packageName, String oemId, String guestWalletId, long initialAttributionTimestamp) {
        Intrinsics.checkNotNullParameter(packageName, "packageName");
        final CountDownLatch countDownLatch = new CountDownLatch(1);
        final Ref.ObjectRef objectRef = new Ref.ObjectRef();
        LinkedHashMap linkedHashMap = new LinkedHashMap();
        linkedHashMap.put(AnalyticsSuperLabels.GAME_PACKAGE_NAME, packageName);
        if (oemId != null) {
            linkedHashMap.put("oemid", oemId);
        }
        if (guestWalletId != null) {
            linkedHashMap.put("guest_uid", guestWalletId);
        }
        linkedHashMap.put("timestamp", String.valueOf(initialAttributionTimestamp));
        this.bdsService.makeRequest("/attribution", "GET", CollectionsKt.emptyList(), linkedHashMap, MapsKt.emptyMap(), MapsKt.emptyMap(), new ServiceResponseListener() { // from class: com.appcoins.sdk.billing.repositories.AttributionRepository$$ExternalSyntheticLambda0
            @Override // com.appcoins.sdk.billing.service.ServiceResponseListener
            public final void onResponseReceived(RequestResponse requestResponse) {
                AttributionRepository.m284getAttributionForUser$lambda3(countDownLatch, objectRef, requestResponse);
            }
        });
        waitForCountDown(countDownLatch);
        return (AttributionResponse) objectRef.element;
    }

    /* JADX INFO: Access modifiers changed from: private */
    /* JADX WARN: Type inference failed for: r4v1, types: [T, com.appcoins.sdk.billing.mappers.AttributionResponse] */
    /* JADX INFO: renamed from: getAttributionForUser$lambda-3, reason: not valid java name */
    public static final void m284getAttributionForUser$lambda3(CountDownLatch countDownLatch, Ref.ObjectRef attributionResponse, RequestResponse requestResponse) {
        Intrinsics.checkNotNullParameter(countDownLatch, "$countDownLatch");
        Intrinsics.checkNotNullParameter(attributionResponse, "$attributionResponse");
        AttributionResponseMapper attributionResponseMapper = new AttributionResponseMapper();
        Intrinsics.checkNotNullExpressionValue(requestResponse, "requestResponse");
        ?? map = attributionResponseMapper.map(requestResponse);
        Integer responseCode = map.getResponseCode();
        if (responseCode != null && ServiceUtils.isSuccess(responseCode.intValue())) {
            attributionResponse.element = map;
        }
        countDownLatch.countDown();
    }

    private final void waitForCountDown(CountDownLatch countDownLatch) {
        try {
            countDownLatch.await(WorkRequest.DEFAULT_BACKOFF_DELAY_MILLIS, TimeUnit.MILLISECONDS);
        } catch (InterruptedException e) {
            Logger.logError(Intrinsics.stringPlus("Timeout getting User Attribution: ", e));
        }
    }
}
