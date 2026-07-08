package com.appcoins.sdk.billing.payflow;

import com.appcoins.billing.sdk.BuildConfig;
import com.appcoins.sdk.billing.listeners.PayflowPriorityStream;
import com.appcoins.sdk.billing.service.BdsService;
import com.appcoins.sdk.billing.utils.ServiceUtils;
import java.util.ArrayList;
import java.util.Comparator;
import kotlin.Lazy;
import kotlin.LazyKt;
import kotlin.Metadata;
import kotlin.collections.CollectionsKt;
import kotlin.comparisons.ComparisonsKt;
import kotlin.jvm.JvmStatic;
import kotlin.jvm.functions.Function0;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: PayflowManager.kt */
/* JADX INFO: loaded from: classes.dex */
@Metadata(d1 = {"\u0000\u001a\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0005\n\u0002\u0010\u0002\n\u0000\bÆ\u0002\u0018\u00002\u00020\u0001B\u0007\b\u0002¢\u0006\u0002\u0010\u0002J\b\u0010\t\u001a\u00020\nH\u0007R\u001b\u0010\u0003\u001a\u00020\u00048BX\u0082\u0084\u0002¢\u0006\f\n\u0004\b\u0007\u0010\b\u001a\u0004\b\u0005\u0010\u0006¨\u0006\u000b"}, d2 = {"Lcom/appcoins/sdk/billing/payflow/PayflowManager;", "", "()V", "payflowRepository", "Lcom/appcoins/sdk/billing/payflow/PayflowRepository;", "getPayflowRepository", "()Lcom/appcoins/sdk/billing/payflow/PayflowRepository;", "payflowRepository$delegate", "Lkotlin/Lazy;", "getPayflowPriorityAsync", "", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
public final class PayflowManager {
    public static final PayflowManager INSTANCE = new PayflowManager();

    /* JADX INFO: renamed from: payflowRepository$delegate, reason: from kotlin metadata */
    private static final Lazy payflowRepository = LazyKt.lazy(new Function0<PayflowRepository>() { // from class: com.appcoins.sdk.billing.payflow.PayflowManager$payflowRepository$2
        /* JADX WARN: Can't rename method to resolve collision */
        @Override // kotlin.jvm.functions.Function0
        public final PayflowRepository invoke() {
            return new PayflowRepository(new BdsService(BuildConfig.PAYFLOW_HOST, 30000));
        }
    });

    private PayflowManager() {
    }

    private final PayflowRepository getPayflowRepository() {
        return (PayflowRepository) payflowRepository.getValue();
    }

    @JvmStatic
    public static final void getPayflowPriorityAsync() {
        INSTANCE.getPayflowRepository().getPayflowPriorityAsync(new PayflowListener() { // from class: com.appcoins.sdk.billing.payflow.PayflowManager$getPayflowPriorityAsync$payflowListener$1
            @Override // com.appcoins.sdk.billing.payflow.PayflowListener
            public void onResponse(PayflowMethodResponse payflowMethodResponse) {
                Intrinsics.checkNotNullParameter(payflowMethodResponse, "payflowMethodResponse");
                Integer responseCode = payflowMethodResponse.getResponseCode();
                if (responseCode == null) {
                    return;
                }
                if (ServiceUtils.isSuccess(responseCode.intValue())) {
                    ArrayList<PaymentFlowMethod> paymentFlowList = payflowMethodResponse.getPaymentFlowList();
                    if (paymentFlowList != null) {
                        ArrayList<PaymentFlowMethod> arrayList = paymentFlowList;
                        if (arrayList.size() > 1) {
                            CollectionsKt.sortWith(arrayList, new Comparator() { // from class: com.appcoins.sdk.billing.payflow.PayflowManager$getPayflowPriorityAsync$payflowListener$1$onResponse$lambda-1$$inlined$sortBy$1
                                /* JADX WARN: Multi-variable type inference failed */
                                @Override // java.util.Comparator
                                public final int compare(T t, T t2) {
                                    return ComparisonsKt.compareValues(Integer.valueOf(((PaymentFlowMethod) t).getPriority()), Integer.valueOf(((PaymentFlowMethod) t2).getPriority()));
                                }
                            });
                        }
                    }
                    PayflowPriorityStream.getInstance().emit(paymentFlowList);
                    return;
                }
                PayflowPriorityStream.getInstance().emit(new ArrayList<>());
            }
        });
    }
}
