package com.appcoins.sdk.billing.usecases.mmp;

import com.appcoins.sdk.billing.Purchase;
import com.appcoins.sdk.billing.managers.BrokerManager;
import com.appcoins.sdk.billing.managers.MMPEventsManager;
import com.appcoins.sdk.billing.managers.ProductV2Manager;
import com.appcoins.sdk.billing.mappers.InappPurchaseResponse;
import com.appcoins.sdk.billing.mappers.Order;
import com.appcoins.sdk.billing.mappers.Price;
import com.appcoins.sdk.billing.mappers.TransactionResponse;
import com.appcoins.sdk.billing.usecases.RetryFailedRequests;
import com.appcoins.sdk.billing.usecases.UseCase;
import com.appcoins.sdk.core.logger.Logger;
import kotlin.Metadata;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: SendSuccessfulPurchaseResponseEvent.kt */
/* JADX INFO: loaded from: classes.dex */
@Metadata(d1 = {"\u0000 \n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0010\u000e\n\u0002\b\u0004\n\u0002\u0010\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\bÆ\u0002\u0018\u00002\u00020\u0001B\u0007\b\u0002¢\u0006\u0002\u0010\u0002J\b\u0010\u0006\u001a\u00020\u0004H\u0002J\b\u0010\u0007\u001a\u00020\u0004H\u0002J\u0011\u0010\b\u001a\u00020\t2\u0006\u0010\n\u001a\u00020\u000bH\u0086\u0002R\u000e\u0010\u0003\u001a\u00020\u0004X\u0082T¢\u0006\u0002\n\u0000R\u000e\u0010\u0005\u001a\u00020\u0004X\u0082T¢\u0006\u0002\n\u0000¨\u0006\f"}, d2 = {"Lcom/appcoins/sdk/billing/usecases/mmp/SendSuccessfulPurchaseResponseEvent;", "Lcom/appcoins/sdk/billing/usecases/UseCase;", "()V", "DEFAULT_PRICE", "", "UNKNOWN_PAYMENT_METHOD", "handleMissingPaymentMethod", "handleMissingPrice", "invoke", "", "purchase", "Lcom/appcoins/sdk/billing/Purchase;", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
public final class SendSuccessfulPurchaseResponseEvent extends UseCase {
    private static final String DEFAULT_PRICE = "0";
    public static final SendSuccessfulPurchaseResponseEvent INSTANCE = new SendSuccessfulPurchaseResponseEvent();
    private static final String UNKNOWN_PAYMENT_METHOD = "unknown";

    private SendSuccessfulPurchaseResponseEvent() {
    }

    public final void invoke(final Purchase purchase) {
        Intrinsics.checkNotNullParameter(purchase, "purchase");
        super.invokeUseCase();
        new Thread(new Runnable() { // from class: com.appcoins.sdk.billing.usecases.mmp.SendSuccessfulPurchaseResponseEvent$$ExternalSyntheticLambda0
            @Override // java.lang.Runnable
            public final void run() {
                SendSuccessfulPurchaseResponseEvent.m300invoke$lambda0(purchase);
            }
        }).start();
    }

    /* JADX INFO: Access modifiers changed from: private */
    /* JADX INFO: renamed from: invoke$lambda-0, reason: not valid java name */
    public static final void m300invoke$lambda0(Purchase purchase) {
        String token;
        Order order;
        Price price;
        Intrinsics.checkNotNullParameter(purchase, "$purchase");
        try {
            token = purchase.getToken();
        } catch (NullPointerException e) {
            Logger.logError("There was an error creating the Successful Purchase event for MMP.", e);
        }
        if (token == null) {
            throw new NullPointerException("Purchase Token is missing.");
        }
        InappPurchaseResponse inappPurchase = ProductV2Manager.INSTANCE.getInappPurchase(token);
        String method = null;
        String reference = (inappPurchase == null || (order = inappPurchase.getOrder()) == null) ? null : order.getReference();
        if (reference == null) {
            throw new NullPointerException("OrderID is missing.");
        }
        TransactionResponse transaction = BrokerManager.INSTANCE.getTransaction(reference);
        String appc = (transaction == null || (price = transaction.getPrice()) == null) ? null : price.getAppc();
        if (appc == null) {
            appc = INSTANCE.handleMissingPrice();
        }
        if (transaction != null) {
            method = transaction.getMethod();
        }
        if (method == null) {
            method = INSTANCE.handleMissingPaymentMethod();
        }
        MMPEventsManager.INSTANCE.sendSuccessfulPurchaseResultEvent(purchase, reference, appc, method);
        RetryFailedRequests.INSTANCE.invoke();
    }

    private final String handleMissingPrice() {
        Logger.logError("There was an error obtaining the Price. Using 0");
        return "0";
    }

    private final String handleMissingPaymentMethod() {
        Logger.logError("There was an error obtaining the Method. Using unknown");
        return "unknown";
    }
}
