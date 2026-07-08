package com.appcoins.sdk.billing.analytics;

import com.appcoins.sdk.billing.analytics.manager.AnalyticsManager;
import com.appcoins.sdk.billing.analytics.manager.EventLogger;
import com.appcoins.sdk.core.logger.Logger;
import com.indicative.client.android.Indicative;
import java.io.Serializable;
import java.util.HashMap;
import java.util.Map;
import kotlin.Metadata;
import kotlin.collections.MapsKt;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: IndicativeEventLogger.kt */
/* JADX INFO: loaded from: classes.dex */
@Metadata(d1 = {"\u0000.\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0010\u0002\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0010$\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\u0018\u00002\u00020\u00012\u00020\u0002B\u0005¢\u0006\u0002\u0010\u0003J6\u0010\u0004\u001a\u00020\u00052\u0006\u0010\u0006\u001a\u00020\u00072\u0014\u0010\b\u001a\u0010\u0012\u0004\u0012\u00020\u0007\u0012\u0004\u0012\u00020\n\u0018\u00010\t2\u0006\u0010\u000b\u001a\u00020\f2\u0006\u0010\r\u001a\u00020\u0007H\u0016¨\u0006\u000e"}, d2 = {"Lcom/appcoins/sdk/billing/analytics/IndicativeEventLogger;", "Lcom/appcoins/sdk/billing/analytics/manager/EventLogger;", "Ljava/io/Serializable;", "()V", "logEvent", "", "eventName", "", "data", "", "", "action", "Lcom/appcoins/sdk/billing/analytics/manager/AnalyticsManager$Action;", "context", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
public final class IndicativeEventLogger implements EventLogger, Serializable {
    @Override // com.appcoins.sdk.billing.analytics.manager.EventLogger
    public void logEvent(String eventName, Map<String, ? extends Object> data, AnalyticsManager.Action action, String context) {
        Intrinsics.checkNotNullParameter(eventName, "eventName");
        Intrinsics.checkNotNullParameter(action, "action");
        Intrinsics.checkNotNullParameter(context, "context");
        if (data == null) {
            data = new HashMap();
        }
        Indicative.recordEvent(eventName, IndicativeAnalytics.INSTANCE.getInstanceId(), (Map<String, Object>) MapsKt.plus(IndicativeAnalytics.INSTANCE.getSuperProperties(), data));
        Logger.logDebug("Called with: eventName = [" + eventName + "], superProperties = [" + IndicativeAnalytics.INSTANCE.getSuperProperties() + "] data = [" + data + "], action = [" + action + "], context = [" + context + "], instanceId = [" + IndicativeAnalytics.INSTANCE.getInstanceId() + ']');
        StringBuilder sb = new StringBuilder("Called with: eventName = [");
        sb.append(eventName);
        sb.append("], superProperties = [");
        sb.append(IndicativeAnalytics.INSTANCE.getLoggableSuperProperties());
        sb.append("], action = [");
        sb.append(action);
        sb.append("], context = [");
        sb.append(context);
        sb.append(']');
        Logger.logInfo(sb.toString());
    }
}
