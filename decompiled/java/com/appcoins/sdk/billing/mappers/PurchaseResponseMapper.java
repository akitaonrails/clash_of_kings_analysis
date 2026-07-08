package com.appcoins.sdk.billing.mappers;

import com.appcoins.sdk.billing.service.RequestResponse;
import com.appcoins.sdk.billing.utils.ServiceUtils;
import com.appcoins.sdk.core.logger.Logger;
import kotlin.KotlinNothingValueException;
import kotlin.Result;
import kotlin.ResultKt;
import kotlin.jvm.internal.Intrinsics;
import org.json.JSONObject;

/* JADX INFO: compiled from: PurchaseResponseMapper.kt */
/* JADX INFO: loaded from: classes.dex */
@kotlin.Metadata(d1 = {"\u0000\u0018\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\u0018\u00002\u00020\u0001B\u0005¢\u0006\u0002\u0010\u0002J\u000e\u0010\u0003\u001a\u00020\u00042\u0006\u0010\u0005\u001a\u00020\u0006¨\u0006\u0007"}, d2 = {"Lcom/appcoins/sdk/billing/mappers/PurchaseResponseMapper;", "", "()V", "map", "Lcom/appcoins/sdk/billing/mappers/PurchaseResponse;", "response", "Lcom/appcoins/sdk/billing/service/RequestResponse;", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
public final class PurchaseResponseMapper {
    public final PurchaseResponse map(RequestResponse response) {
        Intrinsics.checkNotNullParameter(response, "response");
        if (!ServiceUtils.isSuccess(response.getResponseCode()) || response.getResponse() == null) {
            Logger.logError("Failed to obtain Purchase Response. ResponseCode: " + response.getResponseCode() + " | Cause: " + response.getException());
            return new PurchaseResponse(response.getResponseCode(), null, 2, null);
        }
        try {
            Result.Companion companion = Result.INSTANCE;
            PurchaseResponseMapper purchaseResponseMapper = this;
            try {
                JSONObject jSONObject = new JSONObject(response.getResponse());
                String uid = jSONObject.optString("uid");
                String sku = jSONObject.optString("sku");
                String state = jSONObject.optString("state");
                String orderUid = jSONObject.optString("order_uid");
                String it = jSONObject.optString("payload");
                Intrinsics.checkNotNullExpressionValue(it, "it");
                String str = it.length() > 0 ? it : null;
                String created = jSONObject.optString("created");
                JSONObject jSONObject2 = jSONObject.getJSONObject("verification");
                String strOptString = jSONObject2.optString("type");
                Intrinsics.checkNotNullExpressionValue(strOptString, "verificationJson.optString(\"type\")");
                String strOptString2 = jSONObject2.optString("data");
                Intrinsics.checkNotNullExpressionValue(strOptString2, "verificationJson.optString(\"data\")");
                String strOptString3 = jSONObject2.optString("signature");
                Intrinsics.checkNotNullExpressionValue(strOptString3, "verificationJson.optString(\"signature\")");
                Verification verification = new Verification(strOptString, strOptString2, strOptString3);
                int responseCode = response.getResponseCode();
                Intrinsics.checkNotNullExpressionValue(uid, "uid");
                Intrinsics.checkNotNullExpressionValue(sku, "sku");
                Intrinsics.checkNotNullExpressionValue(state, "state");
                Intrinsics.checkNotNullExpressionValue(orderUid, "orderUid");
                Intrinsics.checkNotNullExpressionValue(created, "created");
                return new PurchaseResponse(responseCode, new Purchase(uid, sku, state, orderUid, str, created, verification));
            } catch (Exception e) {
                Logger.logError(Intrinsics.stringPlus("There was an error mapping the Purchase response: ", e));
                return new PurchaseResponse(response.getResponseCode(), null, 2, null);
            }
        } catch (Throwable th) {
            Result.Companion companion2 = Result.INSTANCE;
            Throwable thM766exceptionOrNullimpl = Result.m766exceptionOrNullimpl(Result.m763constructorimpl(ResultKt.createFailure(th)));
            if (thM766exceptionOrNullimpl == null) {
                throw new KotlinNothingValueException();
            }
            Logger.logError(Intrinsics.stringPlus("There was an error mapping the List of Purchases response: ", new Exception(thM766exceptionOrNullimpl)));
            return new PurchaseResponse(response.getResponseCode(), null, 2, null);
        }
    }
}
