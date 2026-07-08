package com.appcoins.sdk.billing.payflow;

import java.util.ArrayList;
import kotlin.Metadata;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: PayflowResponseMapper.kt */
/* JADX INFO: loaded from: classes.dex */
@Metadata(d1 = {"\u0000.\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0002\b\u000b\n\u0002\u0010\u000b\n\u0002\b\u0003\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B+\u0012\b\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\u001a\u0010\u0004\u001a\u0016\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u0005j\n\u0012\u0004\u0012\u00020\u0006\u0018\u0001`\u0007¢\u0006\u0002\u0010\bJ\u0010\u0010\u000e\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\fJ\u001d\u0010\u000f\u001a\u0016\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u0005j\n\u0012\u0004\u0012\u00020\u0006\u0018\u0001`\u0007HÆ\u0003J8\u0010\u0010\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\u001c\b\u0002\u0010\u0004\u001a\u0016\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u0005j\n\u0012\u0004\u0012\u00020\u0006\u0018\u0001`\u0007HÆ\u0001¢\u0006\u0002\u0010\u0011J\u0013\u0010\u0012\u001a\u00020\u00132\b\u0010\u0014\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0015\u001a\u00020\u0003HÖ\u0001J\t\u0010\u0016\u001a\u00020\u0017HÖ\u0001R%\u0010\u0004\u001a\u0016\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u0005j\n\u0012\u0004\u0012\u00020\u0006\u0018\u0001`\u0007¢\u0006\b\n\u0000\u001a\u0004\b\t\u0010\nR\u0015\u0010\u0002\u001a\u0004\u0018\u00010\u0003¢\u0006\n\n\u0002\u0010\r\u001a\u0004\b\u000b\u0010\f¨\u0006\u0018"}, d2 = {"Lcom/appcoins/sdk/billing/payflow/PayflowMethodResponse;", "", "responseCode", "", "paymentFlowList", "Ljava/util/ArrayList;", "Lcom/appcoins/sdk/billing/payflow/PaymentFlowMethod;", "Lkotlin/collections/ArrayList;", "(Ljava/lang/Integer;Ljava/util/ArrayList;)V", "getPaymentFlowList", "()Ljava/util/ArrayList;", "getResponseCode", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "component1", "component2", "copy", "(Ljava/lang/Integer;Ljava/util/ArrayList;)Lcom/appcoins/sdk/billing/payflow/PayflowMethodResponse;", "equals", "", "other", "hashCode", "toString", "", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
public final /* data */ class PayflowMethodResponse {
    private final ArrayList<PaymentFlowMethod> paymentFlowList;
    private final Integer responseCode;

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ PayflowMethodResponse copy$default(PayflowMethodResponse payflowMethodResponse, Integer num, ArrayList arrayList, int i, Object obj) {
        if ((i & 1) != 0) {
            num = payflowMethodResponse.responseCode;
        }
        if ((i & 2) != 0) {
            arrayList = payflowMethodResponse.paymentFlowList;
        }
        return payflowMethodResponse.copy(num, arrayList);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final Integer getResponseCode() {
        return this.responseCode;
    }

    public final ArrayList<PaymentFlowMethod> component2() {
        return this.paymentFlowList;
    }

    public final PayflowMethodResponse copy(Integer responseCode, ArrayList<PaymentFlowMethod> paymentFlowList) {
        return new PayflowMethodResponse(responseCode, paymentFlowList);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof PayflowMethodResponse)) {
            return false;
        }
        PayflowMethodResponse payflowMethodResponse = (PayflowMethodResponse) other;
        return Intrinsics.areEqual(this.responseCode, payflowMethodResponse.responseCode) && Intrinsics.areEqual(this.paymentFlowList, payflowMethodResponse.paymentFlowList);
    }

    public int hashCode() {
        Integer num = this.responseCode;
        int iHashCode = (num == null ? 0 : num.hashCode()) * 31;
        ArrayList<PaymentFlowMethod> arrayList = this.paymentFlowList;
        return iHashCode + (arrayList != null ? arrayList.hashCode() : 0);
    }

    public String toString() {
        return "PayflowMethodResponse(responseCode=" + this.responseCode + ", paymentFlowList=" + this.paymentFlowList + ')';
    }

    public PayflowMethodResponse(Integer num, ArrayList<PaymentFlowMethod> arrayList) {
        this.responseCode = num;
        this.paymentFlowList = arrayList;
    }

    public final Integer getResponseCode() {
        return this.responseCode;
    }

    public final ArrayList<PaymentFlowMethod> getPaymentFlowList() {
        return this.paymentFlowList;
    }
}
