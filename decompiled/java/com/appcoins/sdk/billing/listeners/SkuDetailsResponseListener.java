package com.appcoins.sdk.billing.listeners;

import com.appcoins.sdk.billing.SkuDetails;
import java.util.List;

/* JADX INFO: loaded from: classes.dex */
public interface SkuDetailsResponseListener {
    void onSkuDetailsResponse(int responseCode, List<SkuDetails> skuDetailsList);
}
