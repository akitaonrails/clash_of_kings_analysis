package com.appcoins.sdk.billing.payflow;

import com.appcoins.sdk.billing.service.BdsService;
import com.appcoins.sdk.billing.service.RequestResponse;
import com.appcoins.sdk.billing.service.ServiceResponseListener;
import com.appcoins.sdk.billing.usecases.GetQueriesListForPayflowPriority;
import kotlin.Metadata;
import kotlin.collections.CollectionsKt;
import kotlin.collections.MapsKt;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: PayflowRepository.kt */
/* JADX INFO: loaded from: classes.dex */
@Metadata(d1 = {"\u0000 \n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0010\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\u0018\u0000 \t2\u00020\u0001:\u0001\tB\r\u0012\u0006\u0010\u0002\u001a\u00020\u0003¢\u0006\u0002\u0010\u0004J\u000e\u0010\u0005\u001a\u00020\u00062\u0006\u0010\u0007\u001a\u00020\bR\u000e\u0010\u0002\u001a\u00020\u0003X\u0082\u0004¢\u0006\u0002\n\u0000¨\u0006\n"}, d2 = {"Lcom/appcoins/sdk/billing/payflow/PayflowRepository;", "", "bdsService", "Lcom/appcoins/sdk/billing/service/BdsService;", "(Lcom/appcoins/sdk/billing/service/BdsService;)V", "getPayflowPriorityAsync", "", "payflowListener", "Lcom/appcoins/sdk/billing/payflow/PayflowListener;", "Companion", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
public final class PayflowRepository {
    private static final Companion Companion = new Companion(null);

    @Deprecated
    public static final String PAYFLOW_VERSION = "v2";
    private final BdsService bdsService;

    public PayflowRepository(BdsService bdsService) {
        Intrinsics.checkNotNullParameter(bdsService, "bdsService");
        this.bdsService = bdsService;
    }

    public final void getPayflowPriorityAsync(final PayflowListener payflowListener) {
        Intrinsics.checkNotNullParameter(payflowListener, "payflowListener");
        this.bdsService.makeRequest("/v2/payment_flow", "GET", CollectionsKt.emptyList(), GetQueriesListForPayflowPriority.INSTANCE.invoke(), MapsKt.emptyMap(), MapsKt.emptyMap(), new ServiceResponseListener() { // from class: com.appcoins.sdk.billing.payflow.PayflowRepository$$ExternalSyntheticLambda0
            @Override // com.appcoins.sdk.billing.service.ServiceResponseListener
            public final void onResponseReceived(RequestResponse requestResponse) {
                PayflowRepository.m281getPayflowPriorityAsync$lambda0(payflowListener, requestResponse);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    /* JADX INFO: renamed from: getPayflowPriorityAsync$lambda-0, reason: not valid java name */
    public static final void m281getPayflowPriorityAsync$lambda0(PayflowListener payflowListener, RequestResponse requestResponse) {
        Intrinsics.checkNotNullParameter(payflowListener, "$payflowListener");
        PayflowResponseMapper payflowResponseMapper = new PayflowResponseMapper();
        Intrinsics.checkNotNullExpressionValue(requestResponse, "requestResponse");
        payflowListener.onResponse(payflowResponseMapper.map(requestResponse));
    }

    /* JADX INFO: compiled from: PayflowRepository.kt */
    @Metadata(d1 = {"\u0000\u0012\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0010\u000e\n\u0000\b\u0082\u0003\u0018\u00002\u00020\u0001B\u0007\b\u0002¢\u0006\u0002\u0010\u0002R\u000e\u0010\u0003\u001a\u00020\u0004X\u0086T¢\u0006\u0002\n\u0000¨\u0006\u0005"}, d2 = {"Lcom/appcoins/sdk/billing/payflow/PayflowRepository$Companion;", "", "()V", "PAYFLOW_VERSION", "", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
    private static final class Companion {
        public /* synthetic */ Companion(DefaultConstructorMarker defaultConstructorMarker) {
            this();
        }

        private Companion() {
        }
    }
}
