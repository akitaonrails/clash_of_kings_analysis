package com.appcoins.sdk.billing.webpayment;

import com.appcoins.sdk.billing.analytics.SdkAnalytics;
import com.appcoins.sdk.billing.helpers.WalletUtils;
import com.appcoins.sdk.billing.service.RequestResponse;
import com.appcoins.sdk.billing.utils.ServiceUtils;
import com.appcoins.sdk.core.logger.Logger;
import kotlin.Metadata;
import kotlin.Result;
import kotlin.ResultKt;
import kotlin.jvm.internal.Intrinsics;
import org.json.JSONObject;

/* JADX INFO: compiled from: WebPaymentResponseMapper.kt */
/* JADX INFO: loaded from: classes.dex */
@Metadata(d1 = {"\u0000\u0018\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\u0018\u00002\u00020\u0001B\u0005¢\u0006\u0002\u0010\u0002J\u000e\u0010\u0003\u001a\u00020\u00042\u0006\u0010\u0005\u001a\u00020\u0006¨\u0006\u0007"}, d2 = {"Lcom/appcoins/sdk/billing/webpayment/WebPaymentResponseMapper;", "", "()V", "map", "Lcom/appcoins/sdk/billing/webpayment/WebPaymentResponse;", "response", "Lcom/appcoins/sdk/billing/service/RequestResponse;", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
public final class WebPaymentResponseMapper {
    public final WebPaymentResponse map(RequestResponse response) {
        Object objM763constructorimpl;
        Intrinsics.checkNotNullParameter(response, "response");
        SdkAnalytics sdkAnalytics = WalletUtils.INSTANCE.getSdkAnalytics();
        Integer numValueOf = Integer.valueOf(response.getResponseCode());
        String response2 = response.getResponse();
        Exception exception = response.getException();
        Object obj = null;
        sdkAnalytics.sendCallBackendWebPaymentUrlEvent(numValueOf, response2, exception == null ? null : exception.toString());
        if (!ServiceUtils.isSuccess(response.getResponseCode()) || response.getResponse() == null) {
            Logger.logError("Failed to obtain WebPaymentUrl Response. ResponseCode: " + response.getResponseCode() + " | Cause: " + response.getException());
            return new WebPaymentResponse(Integer.valueOf(response.getResponseCode()), null, 2, null);
        }
        try {
            Result.Companion companion = Result.INSTANCE;
            WebPaymentResponseMapper webPaymentResponseMapper = this;
            objM763constructorimpl = Result.m763constructorimpl(new JSONObject(response.getResponse()).getString("payment_url"));
        } catch (Throwable th) {
            Result.Companion companion2 = Result.INSTANCE;
            objM763constructorimpl = Result.m763constructorimpl(ResultKt.createFailure(th));
        }
        Throwable thM766exceptionOrNullimpl = Result.m766exceptionOrNullimpl(objM763constructorimpl);
        if (thM766exceptionOrNullimpl == null) {
            obj = objM763constructorimpl;
        } else {
            Logger.logError("There was an error mapping the response.", new Exception(thM766exceptionOrNullimpl));
        }
        return new WebPaymentResponse(Integer.valueOf(response.getResponseCode()), (String) obj);
    }
}
