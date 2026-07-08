package com.appcoins.sdk.billing.payflow;

import kotlin.Metadata;

/* JADX INFO: compiled from: PayflowListener.kt */
/* JADX INFO: loaded from: classes.dex */
@Metadata(d1 = {"\u0000\u0016\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\bf\u0018\u00002\u00020\u0001J\u0010\u0010\u0002\u001a\u00020\u00032\u0006\u0010\u0004\u001a\u00020\u0005H&¨\u0006\u0006"}, d2 = {"Lcom/appcoins/sdk/billing/payflow/PayflowListener;", "", "onResponse", "", "payflowMethodResponse", "Lcom/appcoins/sdk/billing/payflow/PayflowMethodResponse;", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
public interface PayflowListener {
    void onResponse(PayflowMethodResponse payflowMethodResponse);
}
