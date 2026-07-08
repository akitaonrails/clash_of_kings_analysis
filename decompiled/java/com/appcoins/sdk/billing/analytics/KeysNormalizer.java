package com.appcoins.sdk.billing.analytics;

import com.appcoins.sdk.billing.analytics.manager.KeyValueNormalizer;
import java.io.Serializable;
import java.util.HashMap;
import java.util.Map;

/* JADX INFO: loaded from: classes.dex */
class KeysNormalizer implements KeyValueNormalizer, Serializable {
    KeysNormalizer() {
    }

    @Override // com.appcoins.sdk.billing.analytics.manager.KeyValueNormalizer
    public Map<String, Object> normalize(Map<String, Object> data) {
        HashMap map = new HashMap();
        for (Map.Entry<String, Object> entry : data.entrySet()) {
            if (entry.getValue() != null) {
                if (entry.getValue().getClass().equals(HashMap.class)) {
                    map.put(entry.getKey(), normalize((HashMap) entry.getValue()));
                } else {
                    map.put(entry.getKey(), entry.getValue());
                }
            }
        }
        return map;
    }
}
