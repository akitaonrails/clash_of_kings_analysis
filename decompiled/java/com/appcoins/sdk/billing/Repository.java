package com.appcoins.sdk.billing;

import com.appcoins.sdk.billing.exceptions.ServiceConnectionException;
import java.util.List;

/* JADX INFO: loaded from: classes.dex */
public interface Repository {
    int consumeAsync(String purchaseToken) throws ServiceConnectionException;

    PurchasesResult getPurchases(String skuType) throws ServiceConnectionException;

    boolean isReady();

    LaunchBillingFlowResult launchBillingFlow(String skuType, String sku, String payload, String oemid, String guestWalletId) throws ServiceConnectionException;

    SkuDetailsResult querySkuDetailsAsync(String skuType, List<String> sku) throws ServiceConnectionException;
}
