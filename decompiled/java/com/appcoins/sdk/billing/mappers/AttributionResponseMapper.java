package com.appcoins.sdk.billing.mappers;

import com.appcoins.sdk.billing.analytics.AnalyticsSuperLabels;
import com.appcoins.sdk.billing.analytics.SdkAnalytics;
import com.appcoins.sdk.billing.helpers.WalletUtils;
import com.appcoins.sdk.billing.service.RequestResponse;
import com.appcoins.sdk.billing.utils.ServiceUtils;
import com.appcoins.sdk.core.logger.Logger;
import kotlin.KotlinNothingValueException;
import kotlin.Result;
import kotlin.ResultKt;
import kotlin.jvm.internal.Intrinsics;
import org.json.JSONObject;

/* JADX INFO: compiled from: AttributionResponseMapper.kt */
/* JADX INFO: loaded from: classes.dex */
@kotlin.Metadata(d1 = {"\u0000\u0018\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\u0018\u00002\u00020\u0001B\u0005¢\u0006\u0002\u0010\u0002J\u000e\u0010\u0003\u001a\u00020\u00042\u0006\u0010\u0005\u001a\u00020\u0006¨\u0006\u0007"}, d2 = {"Lcom/appcoins/sdk/billing/mappers/AttributionResponseMapper;", "", "()V", "map", "Lcom/appcoins/sdk/billing/mappers/AttributionResponse;", "response", "Lcom/appcoins/sdk/billing/service/RequestResponse;", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
public final class AttributionResponseMapper {
    public final AttributionResponse map(RequestResponse response) {
        Intrinsics.checkNotNullParameter(response, "response");
        SdkAnalytics sdkAnalytics = WalletUtils.INSTANCE.getSdkAnalytics();
        Integer numValueOf = Integer.valueOf(response.getResponseCode());
        String response2 = response.getResponse();
        Exception exception = response.getException();
        sdkAnalytics.sendCallBackendAttributionEvent(numValueOf, response2, exception == null ? null : exception.toString());
        if (!ServiceUtils.isSuccess(response.getResponseCode()) || response.getResponse() == null) {
            Logger.logError("Failed to obtain Attribution Response. ResponseCode: " + response.getResponseCode() + " | Cause: " + response.getException());
            return new AttributionResponse(Integer.valueOf(response.getResponseCode()), null, null, null, null, null, null, null, null, 510, null);
        }
        try {
            Result.Companion companion = Result.INSTANCE;
            AttributionResponseMapper attributionResponseMapper = this;
            JSONObject jSONObject = new JSONObject(response.getResponse());
            String it = jSONObject.optString(AnalyticsSuperLabels.GAME_PACKAGE_NAME);
            Intrinsics.checkNotNullExpressionValue(it, "it");
            String str = it.length() > 0 ? it : null;
            String it2 = jSONObject.optString("oemid");
            Intrinsics.checkNotNullExpressionValue(it2, "it");
            String str2 = it2.length() > 0 ? it2 : null;
            String it3 = jSONObject.optString("guest_uid");
            Intrinsics.checkNotNullExpressionValue(it3, "it");
            String str3 = it3.length() > 0 ? it3 : null;
            String it4 = jSONObject.optString("utm_source");
            Intrinsics.checkNotNullExpressionValue(it4, "it");
            String str4 = it4.length() > 0 ? it4 : null;
            String it5 = jSONObject.optString("utm_medium");
            Intrinsics.checkNotNullExpressionValue(it5, "it");
            String str5 = it5.length() > 0 ? it5 : null;
            String it6 = jSONObject.optString("utm_campaign");
            Intrinsics.checkNotNullExpressionValue(it6, "it");
            String str6 = it6.length() > 0 ? it6 : null;
            String it7 = jSONObject.optString("utm_term");
            Intrinsics.checkNotNullExpressionValue(it7, "it");
            String str7 = it7.length() > 0 ? it7 : null;
            String it8 = jSONObject.optString("utm_content");
            Intrinsics.checkNotNullExpressionValue(it8, "it");
            return new AttributionResponse(Integer.valueOf(response.getResponseCode()), str, str2, str3, str4, str5, str6, str7, it8.length() > 0 ? it8 : null);
        } catch (Throwable th) {
            Result.Companion companion2 = Result.INSTANCE;
            Throwable thM766exceptionOrNullimpl = Result.m766exceptionOrNullimpl(Result.m763constructorimpl(ResultKt.createFailure(th)));
            if (thM766exceptionOrNullimpl == null) {
                throw new KotlinNothingValueException();
            }
            Logger.logError("There was an error mapping the response.", new Exception(thM766exceptionOrNullimpl));
            return new AttributionResponse(Integer.valueOf(response.getResponseCode()), null, null, null, null, null, null, null, null, 510, null);
        }
    }
}
