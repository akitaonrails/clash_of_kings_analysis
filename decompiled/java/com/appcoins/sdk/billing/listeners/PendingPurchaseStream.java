package com.appcoins.sdk.billing.listeners;

import android.app.Activity;
import com.appcoins.sdk.billing.BuyItemProperties;
import com.appcoins.sdk.core.logger.Logger;
import kotlin.Pair;

/* JADX INFO: loaded from: classes.dex */
public class PendingPurchaseStream {
    private static PendingPurchaseStream instance;
    private Pair<Activity, BuyItemProperties> value = null;
    private Consumer<Pair<Activity, BuyItemProperties>> collector = null;

    public interface Consumer<BuyItemProperties> {
        void accept(BuyItemProperties value);
    }

    private PendingPurchaseStream() {
    }

    public static synchronized PendingPurchaseStream getInstance() {
        if (instance == null) {
            instance = new PendingPurchaseStream();
        }
        return instance;
    }

    public Pair<Activity, BuyItemProperties> value() {
        return this.value;
    }

    public void emit(Pair<Activity, BuyItemProperties> value) {
        Logger.logInfo("Emitting new value on PendingPurchaseStream.");
        notifyCollector(value);
    }

    public void collect(Consumer<Pair<Activity, BuyItemProperties>> collector) {
        this.collector = collector;
    }

    public void stopCollecting() {
        this.collector = null;
    }

    private void notifyCollector(Pair<Activity, BuyItemProperties> value) {
        this.value = value;
        Consumer<Pair<Activity, BuyItemProperties>> consumer = this.collector;
        if (consumer != null) {
            consumer.accept(value);
        }
    }
}
