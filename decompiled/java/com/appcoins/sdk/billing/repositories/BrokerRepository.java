package com.appcoins.sdk.billing.repositories;

import androidx.work.WorkRequest;
import com.appcoins.sdk.billing.listeners.PurchaseData;
import com.appcoins.sdk.billing.mappers.TransactionResponse;
import com.appcoins.sdk.billing.mappers.TransactionResponseMapper;
import com.appcoins.sdk.billing.service.BdsService;
import com.appcoins.sdk.billing.service.RequestResponse;
import com.appcoins.sdk.billing.service.ServiceResponseListener;
import com.appcoins.sdk.billing.utils.ServiceUtils;
import com.appcoins.sdk.core.logger.Logger;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.TimeUnit;
import kotlin.Metadata;
import kotlin.collections.CollectionsKt;
import kotlin.collections.MapsKt;
import kotlin.jvm.internal.Intrinsics;
import kotlin.jvm.internal.Ref;

/* JADX INFO: compiled from: BrokerRepository.kt */
/* JADX INFO: loaded from: classes.dex */
@Metadata(d1 = {"\u0000*\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0010\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\u0018\u00002\u00020\u0001B\r\u0012\u0006\u0010\u0002\u001a\u00020\u0003¢\u0006\u0002\u0010\u0004J\u0010\u0010\u0005\u001a\u0004\u0018\u00010\u00062\u0006\u0010\u0007\u001a\u00020\bJ\u0010\u0010\t\u001a\u00020\n2\u0006\u0010\u000b\u001a\u00020\fH\u0002R\u000e\u0010\u0002\u001a\u00020\u0003X\u0082\u0004¢\u0006\u0002\n\u0000¨\u0006\r"}, d2 = {"Lcom/appcoins/sdk/billing/repositories/BrokerRepository;", "", "bdsService", "Lcom/appcoins/sdk/billing/service/BdsService;", "(Lcom/appcoins/sdk/billing/service/BdsService;)V", "getTransaction", "Lcom/appcoins/sdk/billing/mappers/TransactionResponse;", PurchaseData.ORDER_ID, "", "waitForCountDown", "", "countDownLatch", "Ljava/util/concurrent/CountDownLatch;", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
public final class BrokerRepository {
    private final BdsService bdsService;

    public BrokerRepository(BdsService bdsService) {
        Intrinsics.checkNotNullParameter(bdsService, "bdsService");
        this.bdsService = bdsService;
    }

    /* JADX WARN: Multi-variable type inference failed */
    public final TransactionResponse getTransaction(String orderId) {
        Intrinsics.checkNotNullParameter(orderId, "orderId");
        final CountDownLatch countDownLatch = new CountDownLatch(1);
        final Ref.ObjectRef objectRef = new Ref.ObjectRef();
        this.bdsService.makeRequest(Intrinsics.stringPlus("/broker/8.20240901/transactions/", orderId), "GET", CollectionsKt.emptyList(), MapsKt.emptyMap(), MapsKt.emptyMap(), MapsKt.emptyMap(), new ServiceResponseListener() { // from class: com.appcoins.sdk.billing.repositories.BrokerRepository$$ExternalSyntheticLambda0
            @Override // com.appcoins.sdk.billing.service.ServiceResponseListener
            public final void onResponseReceived(RequestResponse requestResponse) {
                BrokerRepository.m285getTransaction$lambda2(countDownLatch, objectRef, requestResponse);
            }
        });
        waitForCountDown(countDownLatch);
        return (TransactionResponse) objectRef.element;
    }

    /* JADX INFO: Access modifiers changed from: private */
    /* JADX WARN: Type inference failed for: r4v1, types: [T, com.appcoins.sdk.billing.mappers.TransactionResponse] */
    /* JADX INFO: renamed from: getTransaction$lambda-2, reason: not valid java name */
    public static final void m285getTransaction$lambda2(CountDownLatch countDownLatch, Ref.ObjectRef transaction, RequestResponse requestResponse) {
        Intrinsics.checkNotNullParameter(countDownLatch, "$countDownLatch");
        Intrinsics.checkNotNullParameter(transaction, "$transaction");
        if (requestResponse != null) {
            TransactionResponseMapper transactionResponseMapper = new TransactionResponseMapper();
            Intrinsics.checkNotNullExpressionValue(requestResponse, "requestResponse");
            ?? map = transactionResponseMapper.map(requestResponse);
            Integer responseCode = map.getResponseCode();
            if (responseCode != null && ServiceUtils.isSuccess(responseCode.intValue())) {
                transaction.element = map;
            }
        }
        countDownLatch.countDown();
    }

    private final void waitForCountDown(CountDownLatch countDownLatch) {
        try {
            countDownLatch.await(WorkRequest.DEFAULT_BACKOFF_DELAY_MILLIS, TimeUnit.MILLISECONDS);
        } catch (InterruptedException e) {
            Logger.logError(Intrinsics.stringPlus("Timeout on BrokerRepository: ", e));
        }
    }
}
