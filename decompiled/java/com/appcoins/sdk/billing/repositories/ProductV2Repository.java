package com.appcoins.sdk.billing.repositories;

import androidx.work.WorkRequest;
import com.appcoins.sdk.billing.ResponseCode;
import com.appcoins.sdk.billing.listeners.PurchaseData;
import com.appcoins.sdk.billing.mappers.InappPurchaseResponse;
import com.appcoins.sdk.billing.mappers.InappPurchaseResponseMapper;
import com.appcoins.sdk.billing.mappers.PurchaseResponse;
import com.appcoins.sdk.billing.mappers.PurchaseResponseMapper;
import com.appcoins.sdk.billing.mappers.PurchasesResponse;
import com.appcoins.sdk.billing.mappers.PurchasesResponseMapper;
import com.appcoins.sdk.billing.mappers.SkuDetailsResponse;
import com.appcoins.sdk.billing.mappers.SkuDetailsResponseMapper;
import com.appcoins.sdk.billing.service.BdsService;
import com.appcoins.sdk.billing.service.RequestResponse;
import com.appcoins.sdk.billing.service.ServiceResponseListener;
import com.appcoins.sdk.billing.utils.ServiceUtils;
import com.appcoins.sdk.core.logger.Logger;
import java.util.HashMap;
import java.util.List;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.TimeUnit;
import kotlin.Metadata;
import kotlin.collections.CollectionsKt;
import kotlin.collections.MapsKt;
import kotlin.jvm.internal.Intrinsics;
import kotlin.jvm.internal.Ref;

/* JADX INFO: compiled from: ProductV2Repository.kt */
/* JADX INFO: loaded from: classes.dex */
@Metadata(d1 = {"\u0000^\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0004\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010 \n\u0002\b\u0002\n\u0002\u0010\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u0015\n\u0002\b\u0002\u0018\u00002\u00020\u0001B\r\u0012\u0006\u0010\u0002\u001a\u00020\u0003¢\u0006\u0002\u0010\u0004J&\u0010\u0005\u001a\u00020\u00062\u0006\u0010\u0007\u001a\u00020\b2\u0006\u0010\t\u001a\u00020\b2\u0006\u0010\n\u001a\u00020\b2\u0006\u0010\u000b\u001a\u00020\bJ\u0010\u0010\f\u001a\u0004\u0018\u00010\r2\u0006\u0010\u000b\u001a\u00020\bJ \u0010\u000e\u001a\u0004\u0018\u00010\u000f2\u0006\u0010\n\u001a\u00020\b2\u0006\u0010\u0010\u001a\u00020\b2\u0006\u0010\u000b\u001a\u00020\bJ&\u0010\u0011\u001a\u00020\u00122\u0006\u0010\n\u001a\u00020\b2\u0006\u0010\u0007\u001a\u00020\b2\u0006\u0010\u0013\u001a\u00020\b2\u0006\u0010\u0014\u001a\u00020\bJ*\u0010\u0015\u001a\u0004\u0018\u00010\u00162\u0006\u0010\n\u001a\u00020\b2\f\u0010\u0017\u001a\b\u0012\u0004\u0012\u00020\b0\u00182\n\b\u0002\u0010\u0019\u001a\u0004\u0018\u00010\bJ \u0010\u001a\u001a\u00020\u001b2\u0006\u0010\u001c\u001a\u00020\u001d2\u0006\u0010\u001e\u001a\u00020\u001f2\u0006\u0010 \u001a\u00020!H\u0002J\u0010\u0010\"\u001a\u00020\u001b2\u0006\u0010\u001e\u001a\u00020\u001fH\u0002R\u000e\u0010\u0002\u001a\u00020\u0003X\u0082\u0004¢\u0006\u0002\n\u0000¨\u0006#"}, d2 = {"Lcom/appcoins/sdk/billing/repositories/ProductV2Repository;", "", "bdsService", "Lcom/appcoins/sdk/billing/service/BdsService;", "(Lcom/appcoins/sdk/billing/service/BdsService;)V", "consumePurchaseSync", "", "walletAddress", "", "signature", PurchaseData.PACKAGE_NAME, "purchaseToken", "getInappPurchase", "Lcom/appcoins/sdk/billing/mappers/InappPurchaseResponse;", "getPurchaseSync", "Lcom/appcoins/sdk/billing/mappers/PurchaseResponse;", "authorization", "getPurchasesSync", "Lcom/appcoins/sdk/billing/mappers/PurchasesResponse;", "signedWallet", "type", "getSkuDetails", "Lcom/appcoins/sdk/billing/mappers/SkuDetailsResponse;", "skus", "", "paymentFlow", "handleConsumeResponse", "", "requestResponse", "Lcom/appcoins/sdk/billing/service/RequestResponse;", "countDownLatch", "Ljava/util/concurrent/CountDownLatch;", "responseCode", "", "waitForCountDown", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
public final class ProductV2Repository {
    private final BdsService bdsService;

    public ProductV2Repository(BdsService bdsService) {
        Intrinsics.checkNotNullParameter(bdsService, "bdsService");
        this.bdsService = bdsService;
    }

    /* JADX WARN: Multi-variable type inference failed */
    public final InappPurchaseResponse getInappPurchase(String purchaseToken) {
        Intrinsics.checkNotNullParameter(purchaseToken, "purchaseToken");
        final CountDownLatch countDownLatch = new CountDownLatch(1);
        final Ref.ObjectRef objectRef = new Ref.ObjectRef();
        this.bdsService.makeRequest(Intrinsics.stringPlus("/productv2/8.20240901/inapp/purchases/", purchaseToken), "GET", CollectionsKt.emptyList(), MapsKt.emptyMap(), MapsKt.emptyMap(), MapsKt.emptyMap(), new ServiceResponseListener() { // from class: com.appcoins.sdk.billing.repositories.ProductV2Repository$$ExternalSyntheticLambda4
            @Override // com.appcoins.sdk.billing.service.ServiceResponseListener
            public final void onResponseReceived(RequestResponse requestResponse) {
                ProductV2Repository.m288getInappPurchase$lambda2(countDownLatch, objectRef, requestResponse);
            }
        });
        waitForCountDown(countDownLatch);
        return (InappPurchaseResponse) objectRef.element;
    }

    /* JADX INFO: Access modifiers changed from: private */
    /* JADX WARN: Type inference failed for: r4v1, types: [T, com.appcoins.sdk.billing.mappers.InappPurchaseResponse] */
    /* JADX INFO: renamed from: getInappPurchase$lambda-2, reason: not valid java name */
    public static final void m288getInappPurchase$lambda2(CountDownLatch countDownLatch, Ref.ObjectRef inappPurchase, RequestResponse requestResponse) {
        Intrinsics.checkNotNullParameter(countDownLatch, "$countDownLatch");
        Intrinsics.checkNotNullParameter(inappPurchase, "$inappPurchase");
        if (requestResponse != null) {
            InappPurchaseResponseMapper inappPurchaseResponseMapper = new InappPurchaseResponseMapper();
            Intrinsics.checkNotNullExpressionValue(requestResponse, "requestResponse");
            ?? map = inappPurchaseResponseMapper.map(requestResponse);
            Integer responseCode = map.getResponseCode();
            if (responseCode != null && ServiceUtils.isSuccess(responseCode.intValue())) {
                inappPurchase.element = map;
            }
        }
        countDownLatch.countDown();
    }

    /* JADX WARN: Multi-variable type inference failed */
    /* JADX WARN: Type inference failed for: r8v0, types: [T, com.appcoins.sdk.billing.mappers.PurchasesResponse] */
    public final PurchasesResponse getPurchasesSync(String packageName, String walletAddress, String signedWallet, String type) {
        Intrinsics.checkNotNullParameter(packageName, "packageName");
        Intrinsics.checkNotNullParameter(walletAddress, "walletAddress");
        Intrinsics.checkNotNullParameter(signedWallet, "signedWallet");
        Intrinsics.checkNotNullParameter(type, "type");
        final CountDownLatch countDownLatch = new CountDownLatch(1);
        final Ref.ObjectRef objectRef = new Ref.ObjectRef();
        objectRef.element = new PurchasesResponse(ResponseCode.ERROR.getValue(), null, 2, null);
        ServiceResponseListener serviceResponseListener = new ServiceResponseListener() { // from class: com.appcoins.sdk.billing.repositories.ProductV2Repository$$ExternalSyntheticLambda0
            @Override // com.appcoins.sdk.billing.service.ServiceResponseListener
            public final void onResponseReceived(RequestResponse requestResponse) {
                ProductV2Repository.m290getPurchasesSync$lambda3(objectRef, countDownLatch, requestResponse);
            }
        };
        HashMap map = new HashMap();
        map.put("wallet.address", walletAddress);
        map.put("wallet.signature", signedWallet);
        map.put("type", type);
        map.put("state", "PENDING");
        this.bdsService.makeRequest("/productv2/8.20240901/applications/" + packageName + "/inapp/consumable/purchases", "GET", CollectionsKt.emptyList(), map, MapsKt.emptyMap(), MapsKt.emptyMap(), serviceResponseListener);
        waitForCountDown(countDownLatch);
        return (PurchasesResponse) objectRef.element;
    }

    /* JADX INFO: Access modifiers changed from: private */
    /* JADX WARN: Type inference failed for: r4v1, types: [T, com.appcoins.sdk.billing.mappers.PurchasesResponse] */
    /* JADX INFO: renamed from: getPurchasesSync$lambda-3, reason: not valid java name */
    public static final void m290getPurchasesSync$lambda3(Ref.ObjectRef purchasesResponse, CountDownLatch countDownLatch, RequestResponse requestResponse) {
        Intrinsics.checkNotNullParameter(purchasesResponse, "$purchasesResponse");
        Intrinsics.checkNotNullParameter(countDownLatch, "$countDownLatch");
        PurchasesResponseMapper purchasesResponseMapper = new PurchasesResponseMapper();
        Intrinsics.checkNotNullExpressionValue(requestResponse, "requestResponse");
        purchasesResponse.element = purchasesResponseMapper.map(requestResponse);
        countDownLatch.countDown();
    }

    /* JADX WARN: Multi-variable type inference failed */
    public final PurchaseResponse getPurchaseSync(String packageName, String authorization, String purchaseToken) {
        Intrinsics.checkNotNullParameter(packageName, "packageName");
        Intrinsics.checkNotNullParameter(authorization, "authorization");
        Intrinsics.checkNotNullParameter(purchaseToken, "purchaseToken");
        final CountDownLatch countDownLatch = new CountDownLatch(1);
        final Ref.ObjectRef objectRef = new Ref.ObjectRef();
        ServiceResponseListener serviceResponseListener = new ServiceResponseListener() { // from class: com.appcoins.sdk.billing.repositories.ProductV2Repository$$ExternalSyntheticLambda2
            @Override // com.appcoins.sdk.billing.service.ServiceResponseListener
            public final void onResponseReceived(RequestResponse requestResponse) {
                ProductV2Repository.m289getPurchaseSync$lambda4(objectRef, countDownLatch, requestResponse);
            }
        };
        HashMap map = new HashMap();
        map.put("authorization", Intrinsics.stringPlus("Bearer ", authorization));
        this.bdsService.makeRequest("/productv2/8.20240901/applications/" + packageName + "/inapp/consumable/purchases/" + purchaseToken, "GET", CollectionsKt.emptyList(), MapsKt.emptyMap(), map, MapsKt.emptyMap(), serviceResponseListener);
        waitForCountDown(countDownLatch);
        return (PurchaseResponse) objectRef.element;
    }

    /* JADX INFO: Access modifiers changed from: private */
    /* JADX WARN: Type inference failed for: r4v1, types: [T, com.appcoins.sdk.billing.mappers.PurchaseResponse] */
    /* JADX INFO: renamed from: getPurchaseSync$lambda-4, reason: not valid java name */
    public static final void m289getPurchaseSync$lambda4(Ref.ObjectRef purchaseResponse, CountDownLatch countDownLatch, RequestResponse requestResponse) {
        Intrinsics.checkNotNullParameter(purchaseResponse, "$purchaseResponse");
        Intrinsics.checkNotNullParameter(countDownLatch, "$countDownLatch");
        PurchaseResponseMapper purchaseResponseMapper = new PurchaseResponseMapper();
        Intrinsics.checkNotNullExpressionValue(requestResponse, "requestResponse");
        purchaseResponse.element = purchaseResponseMapper.map(requestResponse);
        countDownLatch.countDown();
    }

    public final int consumePurchaseSync(String walletAddress, String signature, String packageName, String purchaseToken) {
        Intrinsics.checkNotNullParameter(walletAddress, "walletAddress");
        Intrinsics.checkNotNullParameter(signature, "signature");
        Intrinsics.checkNotNullParameter(packageName, "packageName");
        Intrinsics.checkNotNullParameter(purchaseToken, "purchaseToken");
        final CountDownLatch countDownLatch = new CountDownLatch(1);
        final int[] iArr = {ResponseCode.ERROR.getValue()};
        ServiceResponseListener serviceResponseListener = new ServiceResponseListener() { // from class: com.appcoins.sdk.billing.repositories.ProductV2Repository$$ExternalSyntheticLambda3
            @Override // com.appcoins.sdk.billing.service.ServiceResponseListener
            public final void onResponseReceived(RequestResponse requestResponse) {
                ProductV2Repository.m287consumePurchaseSync$lambda5(this.f$0, countDownLatch, iArr, requestResponse);
            }
        };
        HashMap map = new HashMap();
        map.put("wallet.address", walletAddress);
        map.put("wallet.signature", signature);
        this.bdsService.makeRequest("/productv2/8.20240901/applications/" + packageName + "/inapp/purchases/" + purchaseToken + "/consume", "POST", CollectionsKt.emptyList(), map, MapsKt.emptyMap(), MapsKt.emptyMap(), serviceResponseListener);
        waitForCountDown(countDownLatch);
        return iArr[0];
    }

    /* JADX INFO: Access modifiers changed from: private */
    /* JADX INFO: renamed from: consumePurchaseSync$lambda-5, reason: not valid java name */
    public static final void m287consumePurchaseSync$lambda5(ProductV2Repository this$0, CountDownLatch countDownLatch, int[] responseCode, RequestResponse requestResponse) {
        Intrinsics.checkNotNullParameter(this$0, "this$0");
        Intrinsics.checkNotNullParameter(countDownLatch, "$countDownLatch");
        Intrinsics.checkNotNullParameter(responseCode, "$responseCode");
        Intrinsics.checkNotNullExpressionValue(requestResponse, "requestResponse");
        this$0.handleConsumeResponse(requestResponse, countDownLatch, responseCode);
    }

    public static /* synthetic */ SkuDetailsResponse getSkuDetails$default(ProductV2Repository productV2Repository, String str, List list, String str2, int i, Object obj) {
        if ((i & 4) != 0) {
            str2 = null;
        }
        return productV2Repository.getSkuDetails(str, list, str2);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public final SkuDetailsResponse getSkuDetails(String packageName, List<String> skus, String paymentFlow) {
        Intrinsics.checkNotNullParameter(packageName, "packageName");
        Intrinsics.checkNotNullParameter(skus, "skus");
        final CountDownLatch countDownLatch = new CountDownLatch(1);
        final Ref.ObjectRef objectRef = new Ref.ObjectRef();
        ServiceResponseListener serviceResponseListener = new ServiceResponseListener() { // from class: com.appcoins.sdk.billing.repositories.ProductV2Repository$$ExternalSyntheticLambda1
            @Override // com.appcoins.sdk.billing.service.ServiceResponseListener
            public final void onResponseReceived(RequestResponse requestResponse) {
                ProductV2Repository.m291getSkuDetails$lambda6(objectRef, countDownLatch, requestResponse);
            }
        };
        HashMap map = new HashMap();
        map.put("skus", CollectionsKt.joinToString$default(skus, ",", null, null, 0, null, null, 62, null));
        if (paymentFlow != null) {
            map.put("discount_policy", paymentFlow);
        }
        this.bdsService.makeRequest("/productv2/8.20240901/applications/" + packageName + "/inapp/consumables", "GET", CollectionsKt.emptyList(), map, MapsKt.emptyMap(), MapsKt.emptyMap(), serviceResponseListener);
        waitForCountDown(countDownLatch);
        return (SkuDetailsResponse) objectRef.element;
    }

    /* JADX INFO: Access modifiers changed from: private */
    /* JADX WARN: Type inference failed for: r4v1, types: [T, com.appcoins.sdk.billing.mappers.SkuDetailsResponse] */
    /* JADX INFO: renamed from: getSkuDetails$lambda-6, reason: not valid java name */
    public static final void m291getSkuDetails$lambda6(Ref.ObjectRef skuDetailsResponse, CountDownLatch countDownLatch, RequestResponse requestResponse) {
        Intrinsics.checkNotNullParameter(skuDetailsResponse, "$skuDetailsResponse");
        Intrinsics.checkNotNullParameter(countDownLatch, "$countDownLatch");
        SkuDetailsResponseMapper skuDetailsResponseMapper = new SkuDetailsResponseMapper();
        Intrinsics.checkNotNullExpressionValue(requestResponse, "requestResponse");
        skuDetailsResponse.element = skuDetailsResponseMapper.map(requestResponse);
        countDownLatch.countDown();
    }

    private final void handleConsumeResponse(RequestResponse requestResponse, CountDownLatch countDownLatch, int[] responseCode) {
        if (ServiceUtils.isSuccess(requestResponse.getResponseCode())) {
            responseCode[0] = ResponseCode.OK.getValue();
        } else {
            responseCode[0] = ResponseCode.ERROR.getValue();
        }
        countDownLatch.countDown();
    }

    private final void waitForCountDown(CountDownLatch countDownLatch) {
        try {
            countDownLatch.await(WorkRequest.DEFAULT_BACKOFF_DELAY_MILLIS, TimeUnit.MILLISECONDS);
        } catch (InterruptedException e) {
            Logger.logError(Intrinsics.stringPlus("Timeout getting Purchase from ProductV2: ", e));
        }
    }
}
