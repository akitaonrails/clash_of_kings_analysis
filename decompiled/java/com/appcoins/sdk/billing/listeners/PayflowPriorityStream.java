package com.appcoins.sdk.billing.listeners;

import com.appcoins.sdk.billing.helpers.WalletUtils;
import com.appcoins.sdk.billing.payflow.PaymentFlowMethod;
import com.appcoins.sdk.core.logger.Logger;
import java.util.ArrayList;

/* JADX INFO: loaded from: classes.dex */
public class PayflowPriorityStream {
    private static PayflowPriorityStream instance;
    private boolean isFirstValue = true;
    private ArrayList<PaymentFlowMethod> value = null;
    private Consumer<ArrayList<PaymentFlowMethod>> collector = null;

    public interface Consumer<Any> {
        void accept(Any value);
    }

    private PayflowPriorityStream() {
    }

    public static synchronized PayflowPriorityStream getInstance() {
        if (instance == null) {
            instance = new PayflowPriorityStream();
        }
        return instance;
    }

    public ArrayList<PaymentFlowMethod> value() {
        return this.value;
    }

    public void emit(ArrayList<PaymentFlowMethod> value) {
        Logger.logInfo("Emitting new value on PayflowPriorityStream.");
        if (valueHasChanged(value) || this.isFirstValue) {
            Logger.logInfo("Value of PayflowPriorityStream changed or isFirstValue.");
            WalletUtils.INSTANCE.setPaymentFlowMethods(value);
            notifyCollectors(value);
        }
    }

    private boolean valueHasChanged(ArrayList<PaymentFlowMethod> newValue) {
        ArrayList<PaymentFlowMethod> arrayList = this.value;
        if (arrayList != null) {
            return arrayList.equals(newValue);
        }
        return newValue != null;
    }

    public void collect(Consumer<ArrayList<PaymentFlowMethod>> collector) {
        prepareStream();
        this.collector = collector;
    }

    public void stopCollecting() {
        this.collector = null;
    }

    private void prepareStream() {
        this.isFirstValue = true;
    }

    private void notifyCollectors(ArrayList<PaymentFlowMethod> value) {
        this.value = value;
        Consumer<ArrayList<PaymentFlowMethod>> consumer = this.collector;
        if (consumer != null) {
            consumer.accept(value);
        }
    }
}
