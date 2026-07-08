package com.appcoins.sdk.billing;

import android.app.Activity;
import android.content.ActivityNotFoundException;
import android.content.Context;
import android.content.Intent;
import android.os.Looper;
import com.appcoins.sdk.billing.activities.UpdateDialogActivity;
import com.appcoins.sdk.billing.exceptions.ServiceConnectionException;
import com.appcoins.sdk.billing.helpers.PayloadHelper;
import com.appcoins.sdk.billing.helpers.WalletUtils;
import com.appcoins.sdk.billing.listeners.AppCoinsBillingStateListener;
import com.appcoins.sdk.billing.listeners.ConsumeResponseListener;
import com.appcoins.sdk.billing.listeners.PendingPurchaseStream;
import com.appcoins.sdk.billing.listeners.SDKPaymentResponse;
import com.appcoins.sdk.billing.listeners.SkuDetailsResponseListener;
import com.appcoins.sdk.billing.sharedpreferences.AttributionSharedPreferences;
import com.appcoins.sdk.billing.usecases.GetReferralDeeplink;
import com.appcoins.sdk.billing.usecases.ingameupdates.IsUpdateAvailable;
import com.appcoins.sdk.billing.usecases.ingameupdates.LaunchAppUpdate;
import com.appcoins.sdk.core.logger.Logger;
import com.google.android.gms.drive.DriveFile;
import kotlin.Pair;

/* JADX INFO: loaded from: classes.dex */
public class CatapultAppcoinsBilling implements AppcoinsBillingClient, PendingPurchaseStream.Consumer<Pair<Activity, BuyItemProperties>> {
    private final Billing billing;
    private final RepositoryConnection connection;
    private final PurchasesUpdatedListener purchaseFinishedListener;

    @Override // com.appcoins.sdk.billing.AppcoinsBillingClient
    @Deprecated
    public boolean onActivityResult(int requestCode, int resultCode, Intent data) {
        return true;
    }

    public CatapultAppcoinsBilling(Billing billing, RepositoryConnection connection, PurchasesUpdatedListener purchaseFinishedListener) {
        this.billing = billing;
        this.connection = connection;
        this.purchaseFinishedListener = purchaseFinishedListener;
    }

    @Override // com.appcoins.sdk.billing.AppcoinsBillingClient
    public PurchasesResult queryPurchases(String skuType) {
        return this.billing.queryPurchases(skuType);
    }

    @Override // com.appcoins.sdk.billing.AppcoinsBillingClient
    public void querySkuDetailsAsync(SkuDetailsParams skuDetailsParams, SkuDetailsResponseListener onSkuDetailsResponseListener) {
        this.billing.querySkuDetailsAsync(skuDetailsParams, onSkuDetailsResponseListener);
    }

    @Override // com.appcoins.sdk.billing.AppcoinsBillingClient
    public void consumeAsync(String token, ConsumeResponseListener consumeResponseListener) {
        this.billing.consumeAsync(token, consumeResponseListener);
    }

    @Override // com.appcoins.sdk.billing.AppcoinsBillingClient
    public int launchBillingFlow(Activity activity, BillingFlowParams billingFlowParams) {
        try {
            WalletUtils.INSTANCE.getSdkAnalytics().sendPurchaseIntentEvent(billingFlowParams.getSku());
            String strBuildIntentPayload = PayloadHelper.buildIntentPayload(billingFlowParams.getOrderReference(), billingFlowParams.getDeveloperPayload(), billingFlowParams.getOrigin());
            AttributionSharedPreferences attributionSharedPreferences = new AttributionSharedPreferences(activity);
            String oemId = attributionSharedPreferences.getOemId();
            String walletId = attributionSharedPreferences.getWalletId();
            Logger.logDebug("Launching billing flow with payload: " + strBuildIntentPayload + " oemid: " + oemId + " guestWalletId: " + walletId);
            LaunchBillingFlowResult launchBillingFlowResultLaunchBillingFlow = this.billing.launchBillingFlow(billingFlowParams, strBuildIntentPayload, oemId, walletId);
            int responseCode = launchBillingFlowResultLaunchBillingFlow.getResponseCode();
            if (responseCode != ResponseCode.OK.getValue()) {
                Logger.logError("Failed to launch billing flow. ResponseCode: " + responseCode);
                SDKPaymentResponse sDKPaymentResponseCreateErrorTypeResponse = SDKPaymentResponse.INSTANCE.createErrorTypeResponse();
                ApplicationUtils.handleActivityResult(this.billing, sDKPaymentResponseCreateErrorTypeResponse.getResultCode(), sDKPaymentResponseCreateErrorTypeResponse.getIntent(), this.purchaseFinishedListener);
                return responseCode;
            }
            Intent buyIntent = launchBillingFlowResultLaunchBillingFlow.getBuyIntent();
            PaymentsResultsManager.getInstance().collectPaymentResult(this);
            if (buyIntent != null) {
                activity.startActivity(buyIntent);
            }
            return ResponseCode.OK.getValue();
        } catch (ActivityNotFoundException e) {
            e = e;
            return handleErrorTypeResponse(ResponseCode.ERROR.getValue(), e);
        } catch (ServiceConnectionException e2) {
            return handleErrorTypeResponse(ResponseCode.SERVICE_UNAVAILABLE.getValue(), e2);
        } catch (NullPointerException e3) {
            e = e3;
            return handleErrorTypeResponse(ResponseCode.ERROR.getValue(), e);
        }
    }

    private int handleErrorTypeResponse(int value, Exception e) {
        Logger.logError("Failed to launch billing flow.", e);
        SDKPaymentResponse sDKPaymentResponseCreateErrorTypeResponse = SDKPaymentResponse.INSTANCE.createErrorTypeResponse();
        ApplicationUtils.handleActivityResult(this.billing, sDKPaymentResponseCreateErrorTypeResponse.getResultCode(), sDKPaymentResponseCreateErrorTypeResponse.getIntent(), this.purchaseFinishedListener);
        return value;
    }

    @Override // com.appcoins.sdk.billing.AppcoinsBillingClient
    public void startConnection(final AppCoinsBillingStateListener listener) {
        Logger.logInfo("Request to start connection of SDK.");
        if (isReady()) {
            return;
        }
        Logger.logInfo("Starting connection of SDK.");
        PendingPurchaseStream.getInstance().collect(this);
        this.connection.startConnection(listener);
    }

    @Override // com.appcoins.sdk.billing.AppcoinsBillingClient
    public void endConnection() {
        Logger.logInfo("Request to end connection of SDK.");
        if (isReady()) {
            Logger.logInfo("Ending connection of SDK.");
            PendingPurchaseStream.getInstance().stopCollecting();
            this.connection.endConnection();
        }
    }

    @Override // com.appcoins.sdk.billing.AppcoinsBillingClient
    public boolean isReady() {
        return this.billing.isReady();
    }

    @Override // com.appcoins.sdk.billing.AppcoinsBillingClient
    public boolean isAppUpdateAvailable() {
        Logger.logInfo("Request to verify AppUpdateAvailable.");
        if (Looper.myLooper() == Looper.getMainLooper()) {
            Logger.logInfo("Request from MainThread. Cancelling.");
            return false;
        }
        return IsUpdateAvailable.INSTANCE.invoke(WalletUtils.INSTANCE.getContext());
    }

    @Override // com.appcoins.sdk.billing.AppcoinsBillingClient
    public void launchAppUpdateStore(final Context context) {
        Logger.logInfo("Request to launch App Update Store.");
        new Thread(new Runnable() { // from class: com.appcoins.sdk.billing.CatapultAppcoinsBilling$$ExternalSyntheticLambda1
            @Override // java.lang.Runnable
            public final void run() {
                this.f$0.m264x5d554fae(context);
            }
        }).start();
    }

    /* JADX INFO: renamed from: lambda$launchAppUpdateStore$0$com-appcoins-sdk-billing-CatapultAppcoinsBilling, reason: not valid java name */
    /* synthetic */ void m264x5d554fae(Context context) {
        if (isAppUpdateAvailable()) {
            LaunchAppUpdate.INSTANCE.invoke(context);
        }
    }

    @Override // com.appcoins.sdk.billing.AppcoinsBillingClient
    public void launchAppUpdateDialog(final Context context) {
        Logger.logInfo("Request to launch App Update Dialog.");
        new Thread(new Runnable() { // from class: com.appcoins.sdk.billing.CatapultAppcoinsBilling$$ExternalSyntheticLambda0
            @Override // java.lang.Runnable
            public final void run() {
                this.f$0.m263x38f7f312(context);
            }
        }).start();
    }

    /* JADX INFO: renamed from: lambda$launchAppUpdateDialog$1$com-appcoins-sdk-billing-CatapultAppcoinsBilling, reason: not valid java name */
    /* synthetic */ void m263x38f7f312(Context context) {
        if (isAppUpdateAvailable()) {
            Intent intent = new Intent(context.getApplicationContext(), (Class<?>) UpdateDialogActivity.class);
            intent.setFlags(DriveFile.MODE_READ_ONLY);
            context.getApplicationContext().startActivity(intent);
        }
    }

    @Override // com.appcoins.sdk.billing.AppcoinsBillingClient
    public ReferralDeeplink getReferralDeeplink() {
        Logger.logInfo("Request to get Referral Deeplink.");
        if (Looper.myLooper() == Looper.getMainLooper()) {
            Logger.logInfo("Request from MainThread. Cancelling.");
            return new ReferralDeeplink(ResponseCode.DEVELOPER_ERROR, null, null);
        }
        return GetReferralDeeplink.INSTANCE.invoke();
    }

    public Billing getBilling() {
        return this.billing;
    }

    public PurchasesUpdatedListener getPurchaseFinishedListener() {
        return this.purchaseFinishedListener;
    }

    @Override // com.appcoins.sdk.billing.listeners.PendingPurchaseStream.Consumer
    public void accept(final Pair<Activity, BuyItemProperties> value) {
        new Thread(new Runnable() { // from class: com.appcoins.sdk.billing.CatapultAppcoinsBilling$$ExternalSyntheticLambda2
            @Override // java.lang.Runnable
            public final void run() {
                this.f$0.m262lambda$accept$2$comappcoinssdkbillingCatapultAppcoinsBilling(value);
            }
        }).start();
    }

    /* JADX INFO: renamed from: lambda$accept$2$com-appcoins-sdk-billing-CatapultAppcoinsBilling, reason: not valid java name */
    /* synthetic */ void m262lambda$accept$2$comappcoinssdkbillingCatapultAppcoinsBilling(Pair pair) {
        Looper.prepare();
        resumeBillingFlow((Activity) pair.component1(), ((BuyItemProperties) pair.component2()).toBillingFlowParams());
        Looper.loop();
    }

    private void resumeBillingFlow(Activity activity, BillingFlowParams billingFlowParams) {
        Logger.logInfo("Resuming Billing Flow after Wallet Installation.");
        try {
            String strBuildIntentPayload = PayloadHelper.buildIntentPayload(billingFlowParams.getOrderReference(), billingFlowParams.getDeveloperPayload(), billingFlowParams.getOrigin());
            AttributionSharedPreferences attributionSharedPreferences = new AttributionSharedPreferences(activity);
            String oemId = attributionSharedPreferences.getOemId();
            String walletId = attributionSharedPreferences.getWalletId();
            Logger.logDebug("Launching billing flow with payload: " + strBuildIntentPayload + " oemid: " + oemId + " guestWalletId: " + walletId);
            LaunchBillingFlowResult launchBillingFlowResultLaunchBillingFlow = this.billing.launchBillingFlow(billingFlowParams, strBuildIntentPayload, oemId, walletId);
            int responseCode = launchBillingFlowResultLaunchBillingFlow.getResponseCode();
            if (responseCode != ResponseCode.OK.getValue()) {
                Logger.logError("Failed to launch billing flow. ResponseCode: " + responseCode);
                SDKPaymentResponse sDKPaymentResponseCreateErrorTypeResponse = SDKPaymentResponse.INSTANCE.createErrorTypeResponse();
                ApplicationUtils.handleActivityResult(this.billing, sDKPaymentResponseCreateErrorTypeResponse.getResultCode(), sDKPaymentResponseCreateErrorTypeResponse.getIntent(), this.purchaseFinishedListener);
                return;
            }
            Intent buyIntent = launchBillingFlowResultLaunchBillingFlow.getBuyIntent();
            PaymentsResultsManager.getInstance().collectPaymentResult(this);
            if (buyIntent != null) {
                activity.startActivity(buyIntent);
            }
        } catch (ActivityNotFoundException e) {
            e = e;
            handleErrorTypeResponse(ResponseCode.ERROR.getValue(), e);
        } catch (ServiceConnectionException e2) {
            handleErrorTypeResponse(ResponseCode.SERVICE_UNAVAILABLE.getValue(), e2);
        } catch (NullPointerException e3) {
            e = e3;
            handleErrorTypeResponse(ResponseCode.ERROR.getValue(), e);
        }
    }
}
