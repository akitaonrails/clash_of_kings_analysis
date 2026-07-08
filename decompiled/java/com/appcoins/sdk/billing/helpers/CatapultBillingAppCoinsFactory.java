package com.appcoins.sdk.billing.helpers;

import android.content.Context;
import android.util.Base64;
import com.appcoins.sdk.billing.AppCoinsBilling;
import com.appcoins.sdk.billing.AppcoinsBillingClient;
import com.appcoins.sdk.billing.CatapultAppcoinsBilling;
import com.appcoins.sdk.billing.PurchasesUpdatedListener;
import com.appcoins.sdk.billing.RepositoryServiceConnection;
import com.appcoins.sdk.billing.usecases.LogGeneralInformation;
import com.appcoins.sdk.core.logger.Logger;

/* JADX INFO: loaded from: classes.dex */
public class CatapultBillingAppCoinsFactory {
    public static AppcoinsBillingClient BuildAppcoinsBilling(Context context, String base64PublicKey, PurchasesUpdatedListener purchaseFinishedListener) {
        Logger.setupLogger(context);
        Logger.logInfo("Starting setup of AppcoinsBillingClient.");
        LogGeneralInformation.INSTANCE.invoke(context);
        AppCoinsAndroidBillingRepository appCoinsAndroidBillingRepository = new AppCoinsAndroidBillingRepository(3, context.getPackageName());
        RepositoryServiceConnection repositoryServiceConnection = new RepositoryServiceConnection(context.getApplicationContext(), appCoinsAndroidBillingRepository);
        WalletUtils.INSTANCE.setContext(context.getApplicationContext());
        return new CatapultAppcoinsBilling(new AppCoinsBilling(appCoinsAndroidBillingRepository, Base64.decode(base64PublicKey, 0)), repositoryServiceConnection, purchaseFinishedListener);
    }
}
