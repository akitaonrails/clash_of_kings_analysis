package com.appcoins.sdk.billing.mappers;

import com.appcoins.sdk.billing.analytics.SdkAnalytics;
import com.appcoins.sdk.billing.helpers.WalletUtils;
import com.appcoins.sdk.billing.service.RequestResponse;
import com.appcoins.sdk.billing.utils.ServiceUtils;
import com.appcoins.sdk.core.logger.Logger;
import com.facebook.internal.ServerProtocol;
import java.util.ArrayList;
import kotlin.Result;
import kotlin.ResultKt;
import kotlin.jvm.internal.Intrinsics;
import org.json.JSONArray;
import org.json.JSONObject;

/* JADX INFO: compiled from: AppVersionResponseMapper.kt */
/* JADX INFO: loaded from: classes.dex */
@kotlin.Metadata(d1 = {"\u0000\u0018\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\u0018\u00002\u00020\u0001B\u0005¢\u0006\u0002\u0010\u0002J\u000e\u0010\u0003\u001a\u00020\u00042\u0006\u0010\u0005\u001a\u00020\u0006¨\u0006\u0007"}, d2 = {"Lcom/appcoins/sdk/billing/mappers/AppVersionResponseMapper;", "", "()V", "map", "Lcom/appcoins/sdk/billing/mappers/AppVersionResponse;", "response", "Lcom/appcoins/sdk/billing/service/RequestResponse;", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
public final class AppVersionResponseMapper {
    public final AppVersionResponse map(RequestResponse response) {
        Object objM763constructorimpl;
        JSONObject jSONObjectOptJSONObject;
        JSONArray jSONArrayOptJSONArray;
        int length;
        JSONObject jSONObjectOptJSONObject2;
        JSONObject jSONObjectOptJSONObject3;
        Intrinsics.checkNotNullParameter(response, "response");
        if (!ServiceUtils.isSuccess(response.getResponseCode()) || response.getResponse() == null) {
            Logger.logError("Failed to obtain AppVersion Response. ResponseCode: " + response.getResponseCode() + " | Cause: " + response.getException());
            SdkAnalytics sdkAnalytics = WalletUtils.INSTANCE.getSdkAnalytics();
            Integer numValueOf = Integer.valueOf(response.getResponseCode());
            Exception exception = response.getException();
            sdkAnalytics.sendCallBackendAppVersionEvent(numValueOf, null, exception == null ? null : exception.toString());
            return new AppVersionResponse(Integer.valueOf(response.getResponseCode()), null, 2, null);
        }
        try {
            Result.Companion companion = Result.INSTANCE;
            AppVersionResponseMapper appVersionResponseMapper = this;
            JSONObject jSONObject = new JSONObject(response.getResponse());
            ArrayList arrayList = new ArrayList();
            JSONObject jSONObjectOptJSONObject4 = jSONObject.optJSONObject("nodes");
            if (jSONObjectOptJSONObject4 != null && (jSONObjectOptJSONObject = jSONObjectOptJSONObject4.optJSONObject("versions")) != null && (jSONArrayOptJSONArray = jSONObjectOptJSONObject.optJSONArray("list")) != null && (length = jSONArrayOptJSONArray.length()) > 0) {
                int i = 0;
                while (true) {
                    int i2 = i + 1;
                    JSONObject jSONObjectOptJSONObject5 = jSONArrayOptJSONArray.optJSONObject(i);
                    if (jSONObjectOptJSONObject5 != null && (jSONObjectOptJSONObject2 = jSONObjectOptJSONObject5.optJSONObject("file")) != null && (jSONObjectOptJSONObject3 = jSONObjectOptJSONObject2.optJSONObject("hardware")) != null) {
                        arrayList.add(new Version(jSONObjectOptJSONObject2.optInt("vercode"), jSONObjectOptJSONObject3.optInt(ServerProtocol.DIALOG_PARAM_SDK_VERSION)));
                    }
                    if (i2 >= length) {
                        break;
                    }
                    i = i2;
                }
            }
            objM763constructorimpl = Result.m763constructorimpl(new AppVersionResponse(Integer.valueOf(response.getResponseCode()), arrayList));
        } catch (Throwable th) {
            Result.Companion companion2 = Result.INSTANCE;
            objM763constructorimpl = Result.m763constructorimpl(ResultKt.createFailure(th));
        }
        Throwable thM766exceptionOrNullimpl = Result.m766exceptionOrNullimpl(objM763constructorimpl);
        if (thM766exceptionOrNullimpl != null) {
            Logger.logError("There was an error mapping the response.", new Exception(thM766exceptionOrNullimpl));
            objM763constructorimpl = new AppVersionResponse(Integer.valueOf(response.getResponseCode()), null, 2, null);
        }
        AppVersionResponse appVersionResponse = (AppVersionResponse) objM763constructorimpl;
        SdkAnalytics.sendCallBackendAppVersionEvent$default(WalletUtils.INSTANCE.getSdkAnalytics(), Integer.valueOf(response.getResponseCode()), appVersionResponse.toString(), null, 4, null);
        return appVersionResponse;
    }
}
