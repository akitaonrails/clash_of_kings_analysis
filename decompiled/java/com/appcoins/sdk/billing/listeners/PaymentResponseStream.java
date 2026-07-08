package com.appcoins.sdk.billing.listeners;

import com.appcoins.sdk.core.logger.Logger;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

/* JADX INFO: loaded from: classes.dex */
public class PaymentResponseStream {
    private static PaymentResponseStream instance;
    private final List<Consumer<SDKPaymentResponse>> collectors = new ArrayList();

    public interface Consumer<SDKPaymentResponse> {
        void accept(SDKPaymentResponse value);
    }

    private PaymentResponseStream() {
    }

    public static synchronized PaymentResponseStream getInstance() {
        if (instance == null) {
            instance = new PaymentResponseStream();
        }
        return instance;
    }

    public void emit(SDKPaymentResponse value) {
        Logger.logInfo("Emitting new value on PaymentResponseStream.");
        notifyCollectors(value);
    }

    public void collect(Consumer<SDKPaymentResponse> collector) {
        if (this.collectors.contains(collector)) {
            return;
        }
        this.collectors.add(collector);
    }

    private void notifyCollectors(SDKPaymentResponse value) {
        Iterator<Consumer<SDKPaymentResponse>> it = this.collectors.iterator();
        while (it.hasNext()) {
            it.next().accept(value);
        }
    }
}
