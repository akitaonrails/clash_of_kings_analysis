package com.appcoins.sdk.billing.analytics.manager;

import com.appcoins.sdk.core.logger.Logger;
import java.io.Serializable;
import java.util.Collection;
import java.util.HashMap;
import java.util.Map;

/* JADX INFO: loaded from: classes.dex */
public class AnalyticsManager implements Serializable {
    private final KeyValueNormalizer analyticsNormalizer;
    private final Map<EventLogger, Collection<String>> eventLoggers;

    public enum Action {
        CLICK,
        SCROLL,
        INPUT,
        AUTO,
        ROOT,
        VIEW,
        INSTALL,
        OPEN,
        IMPRESSION,
        PULL_REFRESH,
        DISMISS,
        ENDLESS_SCROLL,
        ERROR
    }

    private AnalyticsManager(Map<EventLogger, Collection<String>> eventLoggers, KeyValueNormalizer analyticsNormalizer) {
        this.eventLoggers = eventLoggers;
        this.analyticsNormalizer = analyticsNormalizer;
    }

    public void logEvent(Map<String, Object> data, String eventName, Action action, String context) {
        Logger.logDebug("Called with: eventName = [" + eventName + "], data = [" + data + "],  action = [" + action + "], context = [" + context + "]");
        Map<String, Object> mapNormalize = this.analyticsNormalizer.normalize(data);
        int i = 0;
        for (Map.Entry<EventLogger, Collection<String>> entry : this.eventLoggers.entrySet()) {
            if (entry.getValue().contains(eventName)) {
                entry.getKey().logEvent(eventName, mapNormalize, action, context);
                i++;
            }
        }
        if (i <= 0) {
            Logger.logWarningDebug(eventName + " event not sent ");
        }
    }

    public static class Builder {
        private KeyValueNormalizer analyticsNormalizer;
        private final Map<EventLogger, Collection<String>> eventLoggers = new HashMap();

        public Builder addLogger(EventLogger eventLogger, Collection<String> supportedEvents) {
            this.eventLoggers.put(eventLogger, supportedEvents);
            return this;
        }

        public Builder setAnalyticsNormalizer(KeyValueNormalizer analyticsNormalizer) {
            this.analyticsNormalizer = analyticsNormalizer;
            return this;
        }

        public AnalyticsManager build() {
            if (this.eventLoggers.isEmpty()) {
                throw new IllegalArgumentException("Analytics manager need at least one logger");
            }
            return new AnalyticsManager(this.eventLoggers, this.analyticsNormalizer);
        }
    }
}
