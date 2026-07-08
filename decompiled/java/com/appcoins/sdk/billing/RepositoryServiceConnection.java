package com.appcoins.sdk.billing;

import android.content.ComponentName;
import android.content.Context;
import android.content.ServiceConnection;
import android.os.IBinder;
import com.appcoins.sdk.billing.helpers.WalletUtils;
import com.appcoins.sdk.billing.listeners.AppCoinsBillingStateListener;
import com.appcoins.sdk.billing.listeners.PayflowPriorityStream;
import com.appcoins.sdk.billing.managers.BillingLifecycleManager;
import com.appcoins.sdk.billing.payflow.PaymentFlowMethod;
import com.appcoins.sdk.core.logger.Logger;
import java.util.ArrayList;
import java.util.Iterator;

/* JADX INFO: loaded from: classes.dex */
public class RepositoryServiceConnection implements ServiceConnection, RepositoryConnection, PayflowPriorityStream.Consumer<ArrayList<PaymentFlowMethod>> {
    private final ConnectionLifeCycle connectionLifeCycle;
    private final Context context;
    private AppCoinsBillingStateListener listener;

    public RepositoryServiceConnection(Context context, ConnectionLifeCycle connectionLifeCycle) {
        this.context = context;
        this.connectionLifeCycle = connectionLifeCycle;
    }

    @Override // android.content.ServiceConnection
    public void onServiceConnected(ComponentName name, IBinder service) {
        Logger.logInfo("Service connected.");
        Logger.logDebug("called with: name = [" + name + "], service = [" + service + "]");
        this.connectionLifeCycle.onConnect(name, service, this.listener);
    }

    @Override // android.content.ServiceConnection
    public void onServiceDisconnected(ComponentName name) {
        Logger.logInfo("Service disconnected.");
        Logger.logDebug("called with: name = [" + name + "]");
        this.connectionLifeCycle.onDisconnect(this.listener);
    }

    @Override // android.content.ServiceConnection
    public void onBindingDied(ComponentName name) {
        Logger.logInfo("Binding died.");
        this.connectionLifeCycle.onDisconnect(this.listener);
    }

    @Override // android.content.ServiceConnection
    public void onNullBinding(ComponentName name) {
        Logger.logInfo("Binding is null.");
        this.connectionLifeCycle.onDisconnect(this.listener);
    }

    @Override // com.appcoins.sdk.billing.RepositoryConnection
    public void startConnection(final AppCoinsBillingStateListener listener) {
        Logger.logInfo("Starting connection to the BillingService.");
        this.listener = listener;
        WalletUtils.INSTANCE.startIndicative(this.context.getPackageName());
        BillingLifecycleManager.setupBillingService(this.context);
        initializeObservableForPayflowPriorityChanges();
    }

    private void initializeObservableForPayflowPriorityChanges() {
        Logger.logInfo("Setup collector for PayflowPriorityStream.");
        PayflowPriorityStream.getInstance().collect(this);
    }

    @Override // com.appcoins.sdk.billing.RepositoryConnection
    public void endConnection() {
        Logger.logInfo("Ending connection.");
        BillingLifecycleManager.finishBillingService(this.context);
        PayflowPriorityStream.getInstance().stopCollecting();
        WalletBinderUtil.finishBillingRepository(this.context, this);
    }

    @Override // com.appcoins.sdk.billing.listeners.PayflowPriorityStream.Consumer
    public void accept(ArrayList<PaymentFlowMethod> paymentFlowMethods) {
        Logger.logInfo("New result received from PayflowPriorityStream.");
        if (paymentFlowMethods != null) {
            Logger.logInfo(String.format("PaymentFlowMethods size: %s", Integer.valueOf(paymentFlowMethods.size())));
            Iterator<PaymentFlowMethod> it = paymentFlowMethods.iterator();
            while (it.hasNext()) {
                Logger.logInfo(it.next().toString());
            }
        } else {
            Logger.logInfo("PaymentFlowMethods is null.");
        }
        WalletBinderUtil.finishBillingRepository(this.context, this);
        WalletBinderUtil.initializeBillingRepository(this.context, this, paymentFlowMethods);
    }
}
