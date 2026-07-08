package com.appcoins.sdk.billing;

import java.util.List;

/* JADX INFO: loaded from: classes.dex */
public interface PurchasesUpdatedListener {
    void onPurchasesUpdated(int responseCode, List<Purchase> purchases);
}
