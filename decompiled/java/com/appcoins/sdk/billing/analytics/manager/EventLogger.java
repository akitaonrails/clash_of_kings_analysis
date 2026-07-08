package com.appcoins.sdk.billing.analytics.manager;

import com.appcoins.sdk.billing.analytics.manager.AnalyticsManager;
import java.util.Map;

/* JADX INFO: loaded from: classes.dex */
public interface EventLogger {
    void logEvent(String eventName, Map<String, Object> data, AnalyticsManager.Action action, String context);
}
