package com.appcoins.sdk.billing.listeners;

import com.appcoins.sdk.core.logger.Logger;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

/* JADX INFO: loaded from: classes.dex */
public class WalletPaymentDeeplinkResponseStream {
    private static WalletPaymentDeeplinkResponseStream instance;
    private final List<Consumer<SDKWebResponse>> collectors = new ArrayList();

    public interface Consumer<SDKWebResponse> {
        void accept(SDKWebResponse value);
    }

    private WalletPaymentDeeplinkResponseStream() {
    }

    public static synchronized WalletPaymentDeeplinkResponseStream getInstance() {
        if (instance == null) {
            instance = new WalletPaymentDeeplinkResponseStream();
        }
        return instance;
    }

    public void emit(SDKWebResponse value) {
        Logger.logInfo("Emitting new value on WalletPaymentDeeplinkResponseStream.");
        notifyCollectors(value);
    }

    public void collect(Consumer<SDKWebResponse> collector) {
        if (this.collectors.contains(collector)) {
            return;
        }
        this.collectors.add(collector);
    }

    public void removeCollector(Consumer<SDKWebResponse> collector) {
        this.collectors.remove(collector);
    }

    public Boolean hasCollectors() {
        return Boolean.valueOf(!this.collectors.isEmpty());
    }

    private void notifyCollectors(SDKWebResponse value) {
        Iterator<Consumer<SDKWebResponse>> it = this.collectors.iterator();
        while (it.hasNext()) {
            it.next().accept(value);
        }
    }
}
