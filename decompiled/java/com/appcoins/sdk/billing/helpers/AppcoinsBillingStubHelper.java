package com.appcoins.sdk.billing.helpers;

import android.os.IBinder;
import androidx.core.app.NotificationCompat;
import com.appcoins.billing.AppcoinsBilling;
import com.appcoins.communication.requester.MessageRequesterFactory;
import com.appcoins.sdk.billing.UriCommunicationAppcoinsBilling;
import com.appcoins.sdk.billing.WalletBinderUtil;
import com.appcoins.sdk.billing.sharedpreferences.AttributionSharedPreferences;
import com.appcoins.sdk.billing.webpayment.WebAppcoinsBilling;
import com.appcoins.sdk.core.logger.Logger;
import kotlin.Metadata;
import kotlin.jvm.JvmStatic;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: AppcoinsBillingStubHelper.kt */
/* JADX INFO: loaded from: classes.dex */
@Metadata(d1 = {"\u0000\f\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0003\bÆ\u0002\u0018\u00002\u00020\u0001:\u0001\u0003B\u0007\b\u0002¢\u0006\u0002\u0010\u0002¨\u0006\u0004"}, d2 = {"Lcom/appcoins/sdk/billing/helpers/AppcoinsBillingStubHelper;", "", "()V", "Stub", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
public final class AppcoinsBillingStubHelper {
    public static final AppcoinsBillingStubHelper INSTANCE = new AppcoinsBillingStubHelper();

    private AppcoinsBillingStubHelper() {
    }

    /* JADX INFO: compiled from: AppcoinsBillingStubHelper.kt */
    @Metadata(d1 = {"\u0000\u0018\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\bÆ\u0002\u0018\u00002\u00020\u0001B\u0007\b\u0002¢\u0006\u0002\u0010\u0002J\u0012\u0010\u0003\u001a\u0004\u0018\u00010\u00042\u0006\u0010\u0005\u001a\u00020\u0006H\u0007¨\u0006\u0007"}, d2 = {"Lcom/appcoins/sdk/billing/helpers/AppcoinsBillingStubHelper$Stub;", "", "()V", "asInterface", "Lcom/appcoins/billing/AppcoinsBilling;", NotificationCompat.CATEGORY_SERVICE, "Landroid/os/IBinder;", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
    public static final class Stub {
        public static final Stub INSTANCE = new Stub();

        private Stub() {
        }

        @JvmStatic
        public static final AppcoinsBilling asInterface(IBinder service) {
            UriCommunicationAppcoinsBilling uriCommunicationAppcoinsBillingAsInterface;
            Intrinsics.checkNotNullParameter(service, "service");
            Logger.logInfo("Stub: BindType " + WalletBinderUtil.getBindType() + ", service " + service);
            if (WalletBinderUtil.getBindType() == BindType.BILLING_SERVICE_NOT_INSTALLED) {
                Logger.logInfo("AppcoinsBilling of type WebAppcoinsBilling.");
                return WebAppcoinsBilling.INSTANCE.getInstance();
            }
            AttributionSharedPreferences attributionSharedPreferences = new AttributionSharedPreferences(WalletUtils.INSTANCE.getContext());
            if (WalletBinderUtil.getBindType() == BindType.URI_CONNECTION) {
                Logger.logInfo("AppcoinsBilling of type UriCommunicationAppcoinsBilling.");
                uriCommunicationAppcoinsBillingAsInterface = new UriCommunicationAppcoinsBilling(MessageRequesterFactory.create(WalletUtils.INSTANCE.getContext(), "com.appcoins.wallet", "appcoins://billing/communication/processor/1", "appcoins://billing/communication/requester/1", 30000));
            } else {
                Logger.logInfo("AppcoinsBilling of type WalletBillingService.");
                uriCommunicationAppcoinsBillingAsInterface = AppcoinsBilling.Stub.asInterface(service);
                Intrinsics.checkNotNullExpressionValue(uriCommunicationAppcoinsBillingAsInterface, "asInterface(service)");
            }
            return new AppcoinsBillingWrapper(uriCommunicationAppcoinsBillingAsInterface, attributionSharedPreferences.getWalletId());
        }
    }
}
