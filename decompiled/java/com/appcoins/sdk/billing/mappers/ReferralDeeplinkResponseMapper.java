package com.appcoins.sdk.billing.mappers;

import com.appcoins.sdk.billing.analytics.SdkAnalytics;
import com.appcoins.sdk.billing.helpers.WalletUtils;
import com.appcoins.sdk.billing.service.RequestResponse;
import com.appcoins.sdk.billing.utils.ServiceUtils;
import com.appcoins.sdk.core.logger.Logger;
import kotlin.jvm.internal.Intrinsics;
import org.json.JSONObject;

/* JADX INFO: compiled from: ReferralDeeplinkResponseMapper.kt */
/* JADX INFO: loaded from: classes.dex */
@kotlin.Metadata(d1 = {"\u0000\u0018\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\u0018\u00002\u00020\u0001B\u0005¢\u0006\u0002\u0010\u0002J\u000e\u0010\u0003\u001a\u00020\u00042\u0006\u0010\u0005\u001a\u00020\u0006¨\u0006\u0007"}, d2 = {"Lcom/appcoins/sdk/billing/mappers/ReferralDeeplinkResponseMapper;", "", "()V", "map", "Lcom/appcoins/sdk/billing/mappers/ReferralDeeplinkResponse;", "response", "Lcom/appcoins/sdk/billing/service/RequestResponse;", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
public final class ReferralDeeplinkResponseMapper {
    public final ReferralDeeplinkResponse map(RequestResponse response) {
        Intrinsics.checkNotNullParameter(response, "response");
        SdkAnalytics sdkAnalytics = WalletUtils.INSTANCE.getSdkAnalytics();
        Integer numValueOf = Integer.valueOf(response.getResponseCode());
        String response2 = response.getResponse();
        Exception exception = response.getException();
        sdkAnalytics.sendCallBackendReferralDeeplinkEvent(numValueOf, response2, exception == null ? null : exception.toString());
        if (!ServiceUtils.isSuccess(response.getResponseCode()) || response.getResponse() == null) {
            Logger.logError("Failed to obtain Referral Deeplink Response. ResponseCode: " + response.getResponseCode() + " | Cause: " + response.getException());
            return new ReferralDeeplinkResponse(Integer.valueOf(response.getResponseCode()), null, null, 6, null);
        }
        try {
            JSONObject jSONObject = new JSONObject(response.getResponse());
            String it = jSONObject.optString("store_deeplink");
            Intrinsics.checkNotNullExpressionValue(it, "it");
            if (it.length() <= 0) {
                it = null;
            }
            String it2 = jSONObject.optString("fallback_deeplink");
            Intrinsics.checkNotNullExpressionValue(it2, "it");
            return new ReferralDeeplinkResponse(Integer.valueOf(response.getResponseCode()), it, it2.length() > 0 ? it2 : null);
        } catch (Exception e) {
            Logger.logError("There was an error mapping the response.", e);
            return new ReferralDeeplinkResponse(Integer.valueOf(response.getResponseCode()), null, null, 6, null);
        }
    }
}
