package com.appcoins.sdk.billing;

import android.content.ComponentName;
import android.content.Context;
import android.content.Intent;
import android.content.ServiceConnection;
import com.appcoins.sdk.billing.analytics.SdkAnalytics;
import com.appcoins.sdk.billing.helpers.BindType;
import com.appcoins.sdk.billing.helpers.IBinderWalletNotInstalled;
import com.appcoins.sdk.billing.helpers.WalletUtils;
import com.appcoins.sdk.billing.payflow.PaymentFlowMethod;
import com.appcoins.sdk.billing.webpayment.WebAppcoinsBilling;
import com.appcoins.sdk.core.logger.Logger;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.JvmStatic;
import kotlin.jvm.internal.Intrinsics;
import sfs2x.client.core.SFSEvent;

/* JADX INFO: compiled from: WalletBinderUtil.kt */
/* JADX INFO: loaded from: classes.dex */
@Metadata(d1 = {"\u0000B\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0005\n\u0002\u0010\u000b\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0010\u0002\n\u0002\b\u0002\n\u0002\u0010 \n\u0000\bÆ\u0002\u0018\u00002\u00020\u0001B\u0007\b\u0002¢\u0006\u0002\u0010\u0002J*\u0010\t\u001a\u00020\n2\u0006\u0010\u000b\u001a\u00020\f2\u0006\u0010\r\u001a\u00020\u000e2\u0006\u0010\u000f\u001a\u00020\u00102\b\u0010\u0011\u001a\u0004\u0018\u00010\u0012H\u0002J$\u0010\u0013\u001a\u00020\n2\u0006\u0010\u000b\u001a\u00020\f2\u0006\u0010\r\u001a\u00020\u000e2\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\u0012H\u0002J\u001a\u0010\u0014\u001a\u00020\n2\u0006\u0010\r\u001a\u00020\u000e2\b\u0010\u0011\u001a\u0004\u0018\u00010\u0012H\u0002J\u0018\u0010\u0015\u001a\u00020\u00162\u0006\u0010\u000b\u001a\u00020\f2\u0006\u0010\r\u001a\u00020\u000eH\u0007J(\u0010\u0017\u001a\u00020\u00162\u0006\u0010\u000b\u001a\u00020\f2\u0006\u0010\r\u001a\u00020\u000e2\u000e\u0010\u0018\u001a\n\u0012\u0004\u0012\u00020\u0012\u0018\u00010\u0019H\u0007R*\u0010\u0005\u001a\u0004\u0018\u00010\u00042\b\u0010\u0003\u001a\u0004\u0018\u00010\u00048\u0006@BX\u0087\u000e¢\u0006\u000e\n\u0000\u0012\u0004\b\u0006\u0010\u0002\u001a\u0004\b\u0007\u0010\b¨\u0006\u001a"}, d2 = {"Lcom/appcoins/sdk/billing/WalletBinderUtil;", "", "()V", "<set-?>", "Lcom/appcoins/sdk/billing/helpers/BindType;", "bindType", "getBindType$annotations", "getBindType", "()Lcom/appcoins/sdk/billing/helpers/BindType;", "billingServiceInstalledBehaviour", "", "context", "Landroid/content/Context;", SFSEvent.CONNECTION, "Landroid/content/ServiceConnection;", "serviceIntent", "Landroid/content/Intent;", "paymentFlowMethod", "Lcom/appcoins/sdk/billing/payflow/PaymentFlowMethod;", "bindBillingService", "bindFailedBehaviour", "finishBillingRepository", "", "initializeBillingRepository", "paymentFlowMethods", "", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
public final class WalletBinderUtil {
    public static final WalletBinderUtil INSTANCE = new WalletBinderUtil();
    private static BindType bindType;

    /* JADX INFO: compiled from: WalletBinderUtil.kt */
    @Metadata(k = 3, mv = {1, 5, 1}, xi = 48)
    public /* synthetic */ class WhenMappings {
        public static final /* synthetic */ int[] $EnumSwitchMapping$0;

        static {
            int[] iArr = new int[BindType.values().length];
            iArr[BindType.AIDL.ordinal()] = 1;
            iArr[BindType.BILLING_SERVICE_NOT_INSTALLED.ordinal()] = 2;
            iArr[BindType.URI_CONNECTION.ordinal()] = 3;
            $EnumSwitchMapping$0 = iArr;
        }
    }

    @JvmStatic
    public static /* synthetic */ void getBindType$annotations() {
    }

    private WalletBinderUtil() {
    }

    public static final BindType getBindType() {
        return bindType;
    }

    @JvmStatic
    public static final void initializeBillingRepository(Context context, ServiceConnection connection, List<? extends PaymentFlowMethod> paymentFlowMethods) {
        Intrinsics.checkNotNullParameter(context, "context");
        Intrinsics.checkNotNullParameter(connection, "connection");
        if (paymentFlowMethods != null) {
            for (PaymentFlowMethod paymentFlowMethod : paymentFlowMethods) {
                if (paymentFlowMethod instanceof PaymentFlowMethod.Wallet ? true : paymentFlowMethod instanceof PaymentFlowMethod.GamesHub ? true : paymentFlowMethod instanceof PaymentFlowMethod.AptoideGames) {
                    if (INSTANCE.bindBillingService(context, connection, paymentFlowMethod)) {
                        return;
                    }
                } else if (paymentFlowMethod instanceof PaymentFlowMethod.WebPayment) {
                    Logger.logInfo("Creating WebAppcoinsBilling service.");
                    bindType = BindType.BILLING_SERVICE_NOT_INSTALLED;
                    connection.onServiceConnected(new ComponentName("", "WebAppcoinsBilling"), new IBinderWalletNotInstalled());
                    return;
                }
            }
        }
        if (WalletUtils.INSTANCE.hasBillingServiceInstalled()) {
            Logger.logInfo("Billing App is installed but not used found in PaymentFlowMethods.");
            if (bindBillingService$default(INSTANCE, context, connection, null, 4, null)) {
                return;
            }
        }
        Logger.logInfo("Creating WebAppcoinsBilling service as a fallback.");
        bindType = BindType.BILLING_SERVICE_NOT_INSTALLED;
        connection.onServiceConnected(new ComponentName("", "WebAppcoinsBilling"), new IBinderWalletNotInstalled());
    }

    @JvmStatic
    public static final void finishBillingRepository(Context context, ServiceConnection connection) {
        Intrinsics.checkNotNullParameter(context, "context");
        Intrinsics.checkNotNullParameter(connection, "connection");
        try {
            BindType bindType2 = bindType;
            int i = bindType2 == null ? -1 : WhenMappings.$EnumSwitchMapping$0[bindType2.ordinal()];
            if (i == 1) {
                context.unbindService(connection);
            } else if (i == 2) {
                connection.onServiceDisconnected(new ComponentName(context, (Class<?>) WebAppcoinsBilling.class));
            } else {
                if (i != 3) {
                    return;
                }
                connection.onServiceDisconnected(new ComponentName(context, (Class<?>) UriCommunicationAppcoinsBilling.class));
            }
        } catch (IllegalArgumentException e) {
            Logger.logError(Intrinsics.stringPlus("Failed to finish Billing Repository: ", e));
        }
    }

    private final boolean bindFailedBehaviour(ServiceConnection connection, PaymentFlowMethod paymentFlowMethod) {
        Class<?> cls;
        String simpleName;
        Logger.logError("Failed to Bind to Billing App. Attempting URI Communication Protocol.");
        SdkAnalytics sdkAnalytics = WalletUtils.INSTANCE.getSdkAnalytics();
        String str = "unknown_billing_app";
        if (paymentFlowMethod != null && (cls = paymentFlowMethod.getClass()) != null && (simpleName = cls.getSimpleName()) != null) {
            str = simpleName;
        }
        sdkAnalytics.sendCallBindServiceFailEvent(str, paymentFlowMethod == null ? 1 : paymentFlowMethod.getPriority());
        Logger.logInfo("Establishing URI Communication Protocol with Wallet.");
        bindType = BindType.URI_CONNECTION;
        connection.onServiceConnected(new ComponentName("", "UriCommunicationAppcoinsBilling"), new IBinderWalletNotInstalled());
        return true;
    }

    private final boolean billingServiceInstalledBehaviour(Context context, ServiceConnection connection, Intent serviceIntent, PaymentFlowMethod paymentFlowMethod) {
        if (context.bindService(serviceIntent, connection, 1)) {
            Logger.logInfo("Binding to the wallet aidl.");
            bindType = BindType.AIDL;
            return true;
        }
        return bindFailedBehaviour(connection, paymentFlowMethod);
    }

    static /* synthetic */ boolean bindBillingService$default(WalletBinderUtil walletBinderUtil, Context context, ServiceConnection serviceConnection, PaymentFlowMethod paymentFlowMethod, int i, Object obj) {
        if ((i & 4) != 0) {
            paymentFlowMethod = null;
        }
        return walletBinderUtil.bindBillingService(context, serviceConnection, paymentFlowMethod);
    }

    private final boolean bindBillingService(Context context, ServiceConnection connection, PaymentFlowMethod paymentFlowMethod) {
        Logger.logInfo(Intrinsics.stringPlus("Attempting to bind to a Billing App: ", paymentFlowMethod == null ? null : paymentFlowMethod.getName()));
        String billingServicePackageName = WalletUtils.INSTANCE.getBillingServicePackageName();
        Intent intent = new Intent(WalletUtils.INSTANCE.getBillingServiceIabAction());
        intent.setPackage(billingServicePackageName);
        return billingServiceInstalledBehaviour(context, connection, intent, paymentFlowMethod);
    }
}
