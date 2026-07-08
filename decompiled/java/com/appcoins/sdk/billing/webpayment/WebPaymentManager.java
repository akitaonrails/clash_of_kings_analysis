package com.appcoins.sdk.billing.webpayment;

import com.appcoins.billing.sdk.BuildConfig;
import com.appcoins.sdk.billing.BillingFlowParams;
import com.appcoins.sdk.billing.helpers.UserCountryUtils;
import com.appcoins.sdk.billing.helpers.WalletUtils;
import com.appcoins.sdk.billing.listeners.PurchaseData;
import com.appcoins.sdk.billing.service.BdsService;
import com.appcoins.sdk.billing.sharedpreferences.AttributionSharedPreferences;
import com.appcoins.sdk.billing.usecases.GetOemIdForPackage;
import kotlin.Metadata;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: WebPaymentManager.kt */
/* JADX INFO: loaded from: classes.dex */
@Metadata(d1 = {"\u0000$\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0004\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\u0018\u00002\u00020\u0001B\r\u0012\u0006\u0010\u0002\u001a\u00020\u0003¢\u0006\u0002\u0010\u0004J\u0010\u0010\t\u001a\u00020\n2\b\u0010\u000b\u001a\u0004\u0018\u00010\fR\u0011\u0010\u0002\u001a\u00020\u0003¢\u0006\b\n\u0000\u001a\u0004\b\u0005\u0010\u0006R\u000e\u0010\u0007\u001a\u00020\bX\u0082\u0004¢\u0006\u0002\n\u0000¨\u0006\r"}, d2 = {"Lcom/appcoins/sdk/billing/webpayment/WebPaymentManager;", "", PurchaseData.PACKAGE_NAME, "", "(Ljava/lang/String;)V", "getPackageName", "()Ljava/lang/String;", "webPaymentRepository", "Lcom/appcoins/sdk/billing/webpayment/WebPaymentRepository;", "getWebPaymentUrl", "", "billingFlowParams", "Lcom/appcoins/sdk/billing/BillingFlowParams;", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
public final class WebPaymentManager {
    private final String packageName;
    private final WebPaymentRepository webPaymentRepository;

    public WebPaymentManager(String packageName) {
        Intrinsics.checkNotNullParameter(packageName, "packageName");
        this.packageName = packageName;
        this.webPaymentRepository = new WebPaymentRepository(new BdsService(BuildConfig.PAYFLOW_HOST, 3000));
    }

    public final String getPackageName() {
        return this.packageName;
    }

    public final void getWebPaymentUrl(BillingFlowParams billingFlowParams) {
        AttributionSharedPreferences attributionSharedPreferences = new AttributionSharedPreferences(WalletUtils.INSTANCE.getContext());
        WalletUtils.INSTANCE.setWebPaymentUrl(this.webPaymentRepository.getWebPaymentUrl(this.packageName, UserCountryUtils.getUserCountry(WalletUtils.INSTANCE.getContext()), GetOemIdForPackage.INSTANCE.invoke(this.packageName, WalletUtils.INSTANCE.getContext()), attributionSharedPreferences.getWalletId(), billingFlowParams));
    }
}
