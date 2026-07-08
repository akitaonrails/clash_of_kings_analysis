package com.appcoins.sdk.billing.managers;

import android.content.Context;
import com.appcoins.billing.sdk.BuildConfig;
import com.appcoins.sdk.billing.helpers.WalletUtils;
import com.appcoins.sdk.billing.mappers.ReferralDeeplinkResponse;
import com.appcoins.sdk.billing.mappers.StoreLinkResponse;
import com.appcoins.sdk.billing.repositories.StoreLinkMapperRepository;
import com.appcoins.sdk.billing.service.BdsService;
import com.appcoins.sdk.billing.usecases.GetOemIdForPackage;
import com.appcoins.sdk.billing.usecases.ingameupdates.GetInstallerAppPackage;
import com.appcoins.sdk.core.logger.Logger;
import kotlin.Metadata;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: StoreLinkMapperManager.kt */
/* JADX INFO: loaded from: classes.dex */
@Metadata(d1 = {"\u0000$\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\u0018\u00002\u00020\u0001B\r\u0012\u0006\u0010\u0002\u001a\u00020\u0003¢\u0006\u0002\u0010\u0004J\u0006\u0010\u0007\u001a\u00020\bJ\b\u0010\t\u001a\u0004\u0018\u00010\nR\u000e\u0010\u0002\u001a\u00020\u0003X\u0082\u0004¢\u0006\u0002\n\u0000R\u000e\u0010\u0005\u001a\u00020\u0006X\u0082\u0004¢\u0006\u0002\n\u0000¨\u0006\u000b"}, d2 = {"Lcom/appcoins/sdk/billing/managers/StoreLinkMapperManager;", "", "context", "Landroid/content/Context;", "(Landroid/content/Context;)V", "storeLinkMapperRepository", "Lcom/appcoins/sdk/billing/repositories/StoreLinkMapperRepository;", "getReferralDeeplink", "Lcom/appcoins/sdk/billing/mappers/ReferralDeeplinkResponse;", "getStoreDeepLink", "Lcom/appcoins/sdk/billing/mappers/StoreLinkResponse;", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
public final class StoreLinkMapperManager {
    private final Context context;
    private final StoreLinkMapperRepository storeLinkMapperRepository;

    public StoreLinkMapperManager(Context context) {
        Intrinsics.checkNotNullParameter(context, "context");
        this.context = context;
        this.storeLinkMapperRepository = new StoreLinkMapperRepository(new BdsService(BuildConfig.STORE_LINK_BASE_HOST, 3000));
    }

    public final StoreLinkResponse getStoreDeepLink() {
        Logger.logInfo("Getting Store Deeplink value.");
        String strInvoke = GetOemIdForPackage.INSTANCE.invoke(WalletUtils.INSTANCE.getContext().getPackageName(), WalletUtils.INSTANCE.getContext());
        String strInvoke2 = GetInstallerAppPackage.INSTANCE.invoke(this.context);
        StoreLinkMapperRepository storeLinkMapperRepository = this.storeLinkMapperRepository;
        String packageName = this.context.getPackageName();
        Intrinsics.checkNotNullExpressionValue(packageName, "context.packageName");
        StoreLinkResponse storeDeeplink = storeLinkMapperRepository.getStoreDeeplink(packageName, strInvoke2, strInvoke);
        Logger.logInfo(Intrinsics.stringPlus("Store Deeplink received: ", storeDeeplink));
        return storeDeeplink;
    }

    public final ReferralDeeplinkResponse getReferralDeeplink() {
        Logger.logInfo("Getting Referral Deeplink value.");
        String strInvoke = GetOemIdForPackage.INSTANCE.invoke(WalletUtils.INSTANCE.getContext().getPackageName(), WalletUtils.INSTANCE.getContext());
        String strInvoke2 = GetInstallerAppPackage.INSTANCE.invoke(this.context);
        StoreLinkMapperRepository storeLinkMapperRepository = this.storeLinkMapperRepository;
        String packageName = this.context.getPackageName();
        Intrinsics.checkNotNullExpressionValue(packageName, "context.packageName");
        ReferralDeeplinkResponse referralDeeplink = storeLinkMapperRepository.getReferralDeeplink(packageName, strInvoke2, strInvoke);
        Logger.logInfo(Intrinsics.stringPlus("Referral Deeplink received: ", referralDeeplink));
        return referralDeeplink;
    }
}
